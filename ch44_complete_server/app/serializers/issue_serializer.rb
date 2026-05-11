# frozen_string_literal: true

class IssueSerializer
  def initialize(issue)
    @issue = issue
  end

  def as_json(*)
    {
      id:         @issue.id,
      title:      @issue.title,
      body:       @issue.body,
      state:      @issue.state,
      author:     @issue.author.login,
      created_at: @issue.created_at.iso8601,
      updated_at: @issue.updated_at.iso8601
    }
  end
end
