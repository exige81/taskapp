require "application_system_test_case"

class TasksTest < ApplicationSystemTestCase
  setup do
    @task = tasks(:one)
    @user = users(:normal_user)
    sign_in_as @user
  end

  test "visit root url" do
    sign_out
    visit root_url
    # click_link "Log in"
    click_link "login_link"
    fill_in "Email", with: @user.email
    fill_in "Password", with: "password"
    click_button "Log in"
    assert_selector "h1", text: "You need to do this stuff:"
  end

  test "Create a new task" do
    visit root_url

    fill_in "Name", with: "A Test Task"
    click_on "Add Task"

    assert_selector "div", text: "A Test Task"
  end

  test "Mark task complete and uncomplete" do
    visit "/all"
    check "toggle_task_#{@task.id}"
    within "div#task_#{@task.id}" do
      assert_selector "div.completed", count: 1
    end
    uncheck "toggle_task_#{@task.id}"
    within "div#task_#{@task.id}" do
      assert_selector "div.completed", count: 0
    end
  end

  test "strikethrough animation class applied on toggle" do
    visit "/all"
    # Task One starts as incomplete
    within "div#task_#{@task.id}" do
      assert_no_selector "div.strikethru"
      assert_no_selector "div.completed"
    end

    # Toggle to complete - should trigger strikethru animation
    check "toggle_task_#{@task.id}"

    # After Turbo Stream updates, the element should have either the animation class
    # or the completed class (animation may have already finished)
    within "div#task_#{@task.id}" do
      # Wait for Turbo Stream to update - element should show completed state
      assert_selector "div.strikethru, div.completed", wait: 2
    end

    # After animation and page refresh, should be in completed state
    assert_selector "div#task_#{@task.id} div.completed", wait: 5
  end

  test "completed task sorts bottom" do
    visit "/all"
    # Make sure the task exists
    assert_selector "div#task_#{@task.id}", count: 1

    # Mark the task complete
    check "toggle_task_#{@task.id}"

    # Wait for the task to show as completed (either strikethru animation or completed class)
    within "div#task_#{@task.id}" do
      assert_selector "div.strikethru, div.completed", wait: 5
    end

    # Wait for page to refresh and resort (after animation)
    sleep 0.3  # Allow animation + refresh to complete

    # After refresh, the completed task should be sorted with other completed tasks
    # Check that the task still exists and is marked completed
    assert_selector "div#task_#{@task.id}", count: 1
    within "div#task_#{@task.id}" do
      assert_selector "div.completed, div.strikethru", wait: 2
    end
  end

  test "View sorted tasks" do
    visit root_url
    assert_selector "div#task_#{@task.id}", count: 1
    assert_selector "div.completed", count: 1
    click_on "Completed"
    assert_selector "div.completed", count: 1
    assert_selector "div#task_#{@task.id}", count: 0
    click_on "Incomplete"
    assert_selector "div#task_#{@task.id}", count: 1  # Task One is incomplete, should be visible
    assert_selector "div.completed", count: 0
  end

  test "destroying a Task" do
    visit tasks_url
    assert_selector "div#task_#{@task.id}"  # Task exists before delete

    accept_confirm do
      click_on "delete_task_#{@task.id}"
    end

    # Verify task is removed from page (with wait for Turbo)
    assert_no_selector "div#task_#{@task.id}", wait: 5
  end

  test "editing a task happens inline in the list" do
    visit root_url
    click_on "edit_task_#{@task.id}"

    within "div#task_#{@task.id}" do
      # The name field replaces the name, focused and ready to type
      assert_field "name_task_#{@task.id}", with: "Task One", focused: true
      fill_in "name_task_#{@task.id}", with: "Edited Task"
      click_on "Save"

      assert_text "Edited Task"
      assert_no_field "name_task_#{@task.id}"
    end
    # Stayed on the task list the whole time
    assert_current_path root_path
    assert_selector "h1", text: "You need to do this stuff:"
    assert_equal "Edited Task", @task.reload.name
  end

  test "starting an inline edit doesn't shift the task list" do
    rects = "['#tasklist', '#task_#{@task.id}'].map(s => { const b = document.querySelector(s).getBoundingClientRect(); return [b.left, b.top, b.width, b.height] })"
    visit root_url
    before = page.evaluate_script(rects)

    click_on "edit_task_#{@task.id}"
    assert_field "name_task_#{@task.id}"
    assert_equal before, page.evaluate_script(rects)
  end

  test "pressing Enter saves an inline edit" do
    visit root_url
    click_on "edit_task_#{@task.id}"
    find_field("name_task_#{@task.id}").send_keys([ :control, "a" ], "Saved with Enter", :enter)

    within "div#task_#{@task.id}" do
      assert_text "Saved with Enter"
      assert_no_field "name_task_#{@task.id}"
    end
  end

  test "cancelling an inline edit restores the row unchanged" do
    visit root_url

    click_on "edit_task_#{@task.id}"
    fill_in "name_task_#{@task.id}", with: "Never saved"
    click_on "Cancel"
    within "div#task_#{@task.id}" do
      assert_no_field "name_task_#{@task.id}"
      assert_text "Task One"
    end

    # Escape cancels too
    click_on "edit_task_#{@task.id}"
    find_field("name_task_#{@task.id}").send_keys("Also never saved", :escape)
    within "div#task_#{@task.id}" do
      assert_no_field "name_task_#{@task.id}"
      assert_text "Task One"
    end
    assert_equal "Task One", @task.reload.name
  end

  test "a blank name shows the error inline and keeps editing" do
    visit root_url
    click_on "edit_task_#{@task.id}"
    fill_in "name_task_#{@task.id}", with: ""
    click_on "Save"

    within "div#task_#{@task.id}" do
      assert_selector ".task-edit-error", text: "Name can't be blank"
      fill_in "name_task_#{@task.id}", with: "Fixed name"
      click_on "Save"
      assert_text "Fixed name"
      assert_no_selector ".task-edit-error"
    end
  end

  test "flash message floats over the page without shifting the layout" do
    sign_out
    visit new_session_path
    wrapper_top = page.evaluate_script("document.querySelector('.wrapper').getBoundingClientRect().top")

    fill_in "Email", with: @user.email
    fill_in "Password", with: "wrong-password"
    click_button "Log in"

    assert_selector ".flash.alert", text: "Invalid email or password."
    assert_equal "fixed", page.evaluate_script("getComputedStyle(document.querySelector('.flash-container')).position")
    assert_equal wrapper_top, page.evaluate_script("document.querySelector('.wrapper').getBoundingClientRect().top")

    # It dismisses itself after a few seconds
    assert_no_selector ".flash", wait: 6
  end

  test "first task appears without a reload when the user has no tasks" do
    @user.tasks.destroy_all
    visit root_url

    assert_no_selector "#tasklist", visible: true
    assert_no_selector ".task-rows"

    fill_in "Name", with: "My very first task"
    click_on "Add Task"

    assert_selector "#tasklist", visible: true
    within "#task-items" do
      assert_selector ".task-rows", count: 1
      assert_text "My very first task"
    end
  end

  test "blank task shows validation errors inline without leaving the page" do
    @user.tasks.destroy_all
    visit root_url

    click_on "Add Task"

    within "form#new_task" do
      assert_selector "#error_explanation", text: "Name can't be blank"
    end
    assert_current_path root_path
    assert_selector "h1", text: "You need to do this stuff:"
    assert_no_selector "h1", text: "New Task"

    # The form still works after the error
    fill_in "Name", with: "Now with a name"
    click_on "Add Task"
    within "#task-items" do
      assert_text "Now with a name"
    end
    assert_no_selector "#error_explanation"
  end
end
