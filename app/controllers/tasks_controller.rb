class TasksController < ApplicationController
  allow_unauthenticated_access only: :index
  before_action :set_task, only: [ :show, :edit, :update, :destroy, :toggle ]
  before_action :get_tasks, only: [ :index ]

  # GET /tasks
  def index
    return unless authenticated?

    @tasks ||= Current.user.tasks.unarchived.all_tasks
    @archived_count = Current.user.tasks.archived.count unless @sort == "incomplete"
    @task = Task.new
  end

  # GET /tasks/archived
  # Loaded into the task list's archived-tasks frame when the user asks to
  # see archived tasks. There is no page of its own.
  def archived
    return redirect_to root_url unless turbo_frame_request?

    @tasks = Current.user.tasks.archived
  end

  # GET /tasks/1
  # As a turbo stream, puts the normal task row back (cancelling an inline
  # edit). There is no task page, so a plain visit goes back to the list.
  def show
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_url }
    end
  end

  # GET /tasks/new
  def new
    @task = Task.new
  end

  # GET /tasks/1/edit
  # Swaps the task's row in the list for an inline edit form. There is no
  # separate edit page, so a plain visit goes back to the list.
  def edit
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_url }
    end
  end

  # POST /tasks
  def create
    @task = Current.user.tasks.new(task_params)

    respond_to do |format|
      if @task.save
        format.turbo_stream
        format.html { redirect_back fallback_location: root_url, notice: "Task was successfully created." }
      else
        # Re-render the form in place with its errors instead of navigating
        # away to the standalone "new" page.
        format.turbo_stream { render turbo_stream: turbo_stream.replace("new_task", partial: "form", locals: { task: @task }), status: :unprocessable_entity }
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /tasks/1
  def update
    respond_to do |format|
      if @task.update(task_params)
        format.turbo_stream
        format.html { redirect_to root_url, notice: "Task was successfully updated." }
      else
        format.turbo_stream { render turbo_stream: turbo_stream.replace(@task, partial: "taskrow_edit", locals: { task: @task }), status: :unprocessable_entity }
        format.html { redirect_to root_url, alert: @task.errors.full_messages.to_sentence }
      end
    end
  end

  # DELETE /tasks/1
  def destroy
    @task.destroy
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: root_url, notice: "Task was successfully destroyed." }
    end
  end

  # POST /tasks/1/toggle
  def toggle
    @task.update(completed: !@task.completed?)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_url }
    end
  end

  private

  # Scoped to the signed-in user so one user can't reach another's tasks (404).
  def set_task
    @task = Current.user.tasks.find(params[:id])
  end

  # Gets task based on /:sort parameter
  def get_tasks
    @sort = "all"
    return unless params[:sort]
    if params[:sort] == "incomplete"
      @tasks = Current.user.tasks.todo if authenticated?
      @sort = "incomplete"
    elsif params[:sort] == "completed"
      @tasks = Current.user.tasks.unarchived.done if authenticated?
      @sort = "completed"
    end
  end

  def task_params
    params.require(:task).permit(:name, :completed, :completed_at)
  end
end
