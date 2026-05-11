# frozen_string_literal: true

class RepositorySerializer
  def initialize(repo)
    @repo = repo
  end

  def as_json(*)
    {
      id:          @repo.id,
      name:        @repo.name,
      full_name:   "#{@repo.owner.login}/#{@repo.name}",
      description: @repo.description,
      private:     @repo.private,
      stars:       @repo.stars,
      html_url:    "https://github.com/#{@repo.owner.login}/#{@repo.name}",
      created_at:  @repo.created_at.iso8601,
      updated_at:  @repo.updated_at.iso8601
    }
  end
end
