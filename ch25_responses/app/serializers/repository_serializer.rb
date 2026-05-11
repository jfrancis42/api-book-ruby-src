# frozen_string_literal: true

class RepositorySerializer
  def initialize(repository)
    @repo = repository
  end

  def as_json(*)
    {
      id:       @repo[:id],
      name:     @repo[:name],
      stars:    @repo[:stars],
      html_url: "https://github.com/#{@repo[:name]}"
    }
  end

  def to_json(*args)
    as_json.to_json(*args)
  end
end
