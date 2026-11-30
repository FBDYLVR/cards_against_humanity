FROM ruby:3.3.0-bookworm

# Install Node.js, npm, Yarn, and PostgreSQL client dependencies via apt
RUN apt-get update -qq && \
    apt-get install -y nodejs npm postgresql-client build-essential libpq-dev && \
    npm install -g yarn

WORKDIR /app

# Install Ruby and JS dependencies
COPY .ruby-version Gemfile Gemfile.lock ./
RUN bundle install

COPY package.json yarn.lock ./
RUN yarn install --ignore-engines

# Copy the rest of the application
COPY . .

# Precompile assets for production
RUN RAILS_ENV=production SECRET_KEY_BASE=placeholder NODE_OPTIONS=--openssl-legacy-provider bundle exec rails assets:precompile

EXPOSE 3000
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
