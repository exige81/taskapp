require "test_helper"

class TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @task = tasks(:one)
    @user = users(:normal_user)
    sign_in_as @user
  end

  test "should get index" do
    get tasks_url
    assert_response :success
  end

  test "should get new" do
    get new_task_url
    assert_response :success
  end

  test "only allow signed in users" do
    sign_out
    get new_task_url
    assert_redirected_to new_session_path
  end

  test "cannot view, change, or delete another user's task" do
    sign_out
    sign_in_as users(:other_user)

    get task_url(@task)
    assert_response :not_found
    get edit_task_url(@task)
    assert_response :not_found
    patch task_url(@task), params: { task: { name: "Hijacked" } }
    assert_response :not_found
    post toggle_task_url(@task), as: :turbo_stream
    assert_response :not_found
    assert_no_difference("Task.count") { delete task_url(@task) }
    assert_response :not_found

    @task.reload
    assert_equal "Task One", @task.name
    assert_not @task.completed?
  end

  test "should create task" do
    assert_difference("Task.count") do
      post tasks_url, params: { task: { name: @task.name } }
    end

    assert_redirected_to root_url
  end

  test "visiting a task directly goes back to the task list" do
    get task_url(@task)
    assert_redirected_to root_url
  end

  test "visiting edit directly goes back to the task list" do
    get edit_task_url(@task)
    assert_redirected_to root_url
  end

  test "invalid HTML update goes back to the list with the error" do
    patch task_url(@task), params: { task: { name: "" } }
    assert_redirected_to root_url
    assert_equal "Name can't be blank", flash[:alert]
  end

  test "should update task" do
    patch task_url(@task), params: { task: { name: @task.name } }
    assert_redirected_to root_url
  end

  test "edit as a turbo stream swaps the row for the inline form" do
    get edit_task_url(@task), as: :turbo_stream
    assert_response :success
    assert_select "turbo-stream[action=replace][target=?]", "task_#{@task.id}"
    assert_select "form#edit_form_task_#{@task.id} input#name_task_#{@task.id}[value=?]", @task.name
  end

  test "show as a turbo stream puts the normal row back" do
    get task_url(@task), as: :turbo_stream
    assert_response :success
    assert_select "turbo-stream[action=replace][target=?]", "task_#{@task.id}"
    assert_select "a#edit_task_#{@task.id}"
  end

  test "update as a turbo stream replaces the row with the saved task" do
    patch task_url(@task), params: { task: { name: "Renamed" } }, as: :turbo_stream
    assert_response :success
    assert_select "turbo-stream[action=replace][target=?]", "task_#{@task.id}"
    assert_equal "Renamed", @task.reload.name
  end

  test "invalid update as a turbo stream re-renders the inline form with errors" do
    patch task_url(@task), params: { task: { name: "" } }, as: :turbo_stream
    assert_response :unprocessable_entity
    assert_select "form#edit_form_task_#{@task.id}"
    assert_select ".task-edit-error", text: "Name can't be blank"
    assert_not_equal "", @task.reload.name
  end

  test "should destroy task" do
    assert_difference("Task.count", -1) do
      delete task_url(@task)
    end

    assert_redirected_to root_url
  end

  test "should toggle task" do
    original_state = @task.completed?
    post toggle_task_url(@task), as: :turbo_stream
    assert_response :success
    @task.reload
    assert_not_equal original_state, @task.completed?
  end

  test "should accept sort param" do
    get "/all"
    assert_response :success
  end

  test "delete should redirect back when sort param used" do
    delete task_url(@task), headers: { "HTTP_REFERER" => "http://www.example.com/completed" }
    assert_redirected_to "/completed"
  end

  # A non-Turbo update always goes back to the task list, wherever it came from.
  test "update should redirect to root after edit" do
    patch task_url(@task),
      params: { task: { name: @task.name } },
      headers: { "HTTP_REFERER" => "http://www.example.com/completed" }
    assert_redirected_to root_url
  end

  test "create should redirect back when sort param used" do
    post tasks_url,
        params: { task: { name: @task.name } },
        headers: { "HTTP_REFERER" => "http://www.example.com/completed" }
    assert_redirected_to "/completed"
  end

  test "index leaves out archived tasks and links to them" do
    archived = archived_task_for(@user)

    get root_url
    assert_select "#task_#{archived.id}", count: 0
    assert_select "#task_#{tasks(:completed_task).id}"
    assert_select "a#archived_tasks_link[href=?]", archived_tasks_path, text: "Show archived tasks (1)"
    assert_select "turbo-frame#archived-tasks[hidden]"

    get "/completed"
    assert_select "#task_#{archived.id}", count: 0
    assert_select "a#archived_tasks_link"
  end

  test "index has no archived link when nothing is archived or only incomplete tasks are shown" do
    get root_url
    assert_select "a#archived_tasks_link", count: 0
    assert_select "turbo-frame#archived-tasks", count: 0

    archived_task_for(@user)
    get "/incomplete"
    assert_select "a#archived_tasks_link", count: 0
  end

  test "archived tasks load into the archived-tasks frame" do
    archived = archived_task_for(@user)
    other = archived_task_for(users(:other_user))

    get archived_tasks_url, headers: { "Turbo-Frame" => "archived-tasks" }
    assert_response :success
    assert_select "turbo-frame#archived-tasks #task_#{archived.id}"
    assert_select "#task_#{other.id}", count: 0
    assert_select "#task_#{tasks(:completed_task).id}", count: 0
  end

  test "visiting archived tasks directly goes back to the task list" do
    get archived_tasks_url
    assert_redirected_to root_url
  end

  private

  def archived_task_for(user)
    user.tasks.create!(name: "Archived for #{user.email}", completed: true).tap do |task|
      task.update_columns(completed_at: 2.years.ago)
    end
  end
end
