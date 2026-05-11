# frozen_string_literal: true

module V1
  class IssuesController < ApplicationController
    before_action :set_repository
    before_action :set_issue, only: %i[show update destroy]

    def index
      issues = @repository.issues.includes(:author).order(created_at: :desc)
      issues = issues.where(state: params[:state]) if params[:state].present?

      render json: {
        data: issues.map { |i| IssueSerializer.new(i).as_json },
        meta: { total: issues.count }
      }
    end

    def show
      render json: { data: IssueSerializer.new(@issue).as_json }
    end

    def create
      issue = @repository.issues.build(issue_params)
      issue.author = current_user

      if issue.save
        render json: { data: IssueSerializer.new(issue).as_json },
               status: :created,
               location: v1_repository_issue_url(@repository, issue)
      else
        render_error("Validation failed",
                     status: :unprocessable_entity,
                     details: issue.errors.to_hash)
      end
    end

    def update
      if @issue.update(issue_params)
        render json: { data: IssueSerializer.new(@issue).as_json }
      else
        render_error("Validation failed",
                     status: :unprocessable_entity,
                     details: @issue.errors.to_hash)
      end
    end

    def destroy
      @issue.destroy!
      head :no_content
    end

    private

    def set_repository
      @repository = Repository.find(params[:repository_id])
    end

    def set_issue
      @issue = @repository.issues.find(params[:id])
    end

    def issue_params
      params.require(:issue).permit(:title, :body, :state)
    end
  end
end
