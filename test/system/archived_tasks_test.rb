require "application_system_test_case"

class ArchivedTasksTest < ApplicationSystemTestCase
  setup do
    @user = users(:normal_user)
    @archived = @user.tasks.create!(name: "Filed taxes last year", completed: true)
    @archived.update_columns(completed_at: 2.years.ago)
    sign_in_as @user
  end

  test "archived tasks are hidden until shown, and can be hidden again" do
    visit root_url
    assert_selector "#task_#{tasks(:one).id}"
    assert_no_text "Filed taxes last year"

    click_link "Show archived tasks (1)"
    within "#archived-tasks" do
      assert_selector "#task_#{@archived.id} .task-name.completed", text: "Filed taxes last year"
    end
    # Same table, so the archived rows line up with the rest of the list.
    assert_selector "#tasklist #archived-tasks"

    click_link "Hide archived tasks"
    assert_no_text "Filed taxes last year"

    click_link "Show archived tasks (1)"
    assert_text "Filed taxes last year"
  end

  test "an archived task can be marked incomplete from the archive" do
    visit root_url
    click_link "Show archived tasks (1)"
    uncheck "toggle_task_#{@archived.id}"

    # After the erase animation the list reloads with the task back in it.
    assert_no_selector "#archived_tasks_link", wait: 5
    within "#task-items" do
      assert_selector "#task_#{@archived.id}", text: "Filed taxes last year"
    end
    assert_not @archived.reload.archived?
  end

  test "an archived task can be deleted from the archive" do
    visit root_url
    click_link "Show archived tasks (1)"
    accept_confirm { click_link "delete_task_#{@archived.id}" }

    assert_no_selector "#task_#{@archived.id}"
    assert_not Task.exists?(@archived.id)
  end

  test "an archived task can be renamed inline from the archive" do
    visit root_url
    click_link "Show archived tasks (1)"
    click_link "edit_task_#{@archived.id}"
    within "#archived-tasks #task_#{@archived.id}" do
      fill_in "Task name", with: "Filed taxes in 2024"
      click_button "save_task_#{@archived.id}"
      assert_selector ".task-name", text: "Filed taxes in 2024"
    end
    assert_equal "Filed taxes in 2024", @archived.reload.name
  end

  # Regression: an empty absolutely positioned footer used to sit over the
  # bottom of long pages, so only the top few pixels of this link were
  # clickable.
  test "the whole archived tasks link is clickable at the end of a long list" do
    30.times { |i| @user.tasks.create!(name: "Filler task #{i}") }
    visit root_url

    hits = page.evaluate_script(<<~'JS')
      (() => {
        const link = document.getElementById("archived_tasks_link")
        link.scrollIntoView({ block: "center" })
        const r = link.getBoundingClientRect()
        const x = r.left + r.width / 2
        return [ r.top + 1, r.top + r.height / 2, r.bottom - 1 ]
          .map(y => document.elementFromPoint(x, y) === link)
      })()
    JS
    assert_equal [ true, true, true ], hits

    click_link "Show archived tasks (1)"
    assert_text "Filed taxes last year"
  end
end
