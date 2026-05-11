# frozen_string_literal: true

class RepositoriesController < ApplicationController
  PER_PAGE = 5

  def index
    @repos = Repository.all
                       .order(created_at: :desc)
                       .page(params[:page])
                       .per(PER_PAGE)

    set_link_header(@repos)

    render json: {
      data:  @repos.map { |r|
               { id: r.id, name: r.name, stars: r.stars }
             },
      meta:  {
        current_page: @repos.current_page,
        total_pages:  @repos.total_pages,
        total_count:  @repos.total_count,
        per_page:     @repos.limit_value
      }
    }
  end

  private

  def pagination_links(collection)
    base = request.base_url + request.path
    links = {}
    links[:first] = "#{base}?page=1"
    links[:last]  = "#{base}?page=#{collection.total_pages}"
    links[:prev]  = "#{base}?page=#{collection.prev_page}" if collection.prev_page
    links[:next]  = "#{base}?page=#{collection.next_page}" if collection.next_page
    links
  end

  def set_link_header(collection)
    links = pagination_links(collection)
      .map { |rel, url| "<#{url}>; rel=\"#{rel}\"" }
      .join(", ")
    response.set_header("Link", links) if links.present?
  end
end
