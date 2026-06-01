# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## About

Solution to the Le Wagon [Watch List challenge](https://github.com/lewagon/fullstack-challenges/blob/master/05-Rails/04-Rails-mister-cocktail/02-Watch-List/README.md). A Rails app where users manage named lists of movies, bookmark movies onto lists, and write reviews for lists.

## Commands

```bash
# Setup
bin/setup                     # install dependencies and prepare DB

# Development server
bin/rails server              # start Puma on localhost:3000

# Database
bin/rails db:create db:migrate
bin/rails db:seed             # seeds movies via db/seeds.rb

# Tests (RSpec)
bundle exec rspec             # run all specs
bundle exec rspec spec/path/to/file_spec.rb  # run a single file
```

## Architecture

**Data model**

- `List` — named watch list; has many `Bookmark`s (join model) and many `Movie`s through bookmarks; has many `Review`s; has one Active Storage photo attached.
- `Movie` — title + overview + poster_url + rating; seeded from an external source (not user-created via UI).
- `Bookmark` — joins `List` ↔ `Movie` with an optional comment; a movie can be on multiple lists.
- `Review` — belongs to a `List` (not a movie); has integer rating + optional comment.

**Routes** (`config/routes.rb`)

```
root → lists#index
lists             (index, new, create, show, destroy)
lists/:id/bookmarks (new, create)
lists/:id/reviews   (create)
bookmarks/:id       (destroy)
reviews/:id         (destroy)
```

Bookmarks and reviews are created as nested resources under a list, but destroyed as top-level resources.

**Controllers**

- `BookmarksController#create` — assigns `@list` from `params[:list_id]`, then saves; on failure re-renders `bookmarks/new` with a fresh `@review` instance (needed by the list show form).
- `ReviewsController#create` — on failure re-renders `lists/show` with a fresh `@bookmark` instance.

**Frontend**

- Stimulus controllers in `app/javascript/controllers/`: `star_rating_controller.js` (wraps `star-rating.js`) and `tom_select_controller.js` (wraps TomSelect for the movie select input).
- Stylesheets follow Le Wagon's SCSS structure: `config/` for variables, `components/` and `pages/` each with an `_index.scss` that imports partials. Add new `.scss` files to the matching `_index.scss`.
- Bootstrap 5 + Font Awesome 6 via `sassc-rails`/`autoprefixer-rails`.
- Forms use `simple_form` with Bootstrap config.

**Image uploads** — `List` uses Active Storage (`has_one_attached :photo`) backed by Cloudinary (gem present; configure via `.env`).
