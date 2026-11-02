# syntax=docker/dockerfile:1
# Imagem de DESENVOLVIMENTO (usada pelo docker-compose.yml).
# A imagem de produção (Thruster/Kamal) será tratada na fase de deploy.

ARG RUBY_VERSION=3.3
FROM docker.io/library/ruby:${RUBY_VERSION}-slim

WORKDIR /rails

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      curl \
      fonts-dejavu-core \
      git \
      libsqlite3-dev \
      sqlite3 \
      libyaml-dev \
      pkg-config \
      libvips \
      vim \
    && rm -rf /var/lib/apt/lists /var/cache/apt/archives

ENV RAILS_ENV="development" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_JOBS="4" \
    BUNDLE_RETRY="3" \
    EDITOR="vim"

COPY Gemfile Gemfile.lock ./
RUN gem install bundler -v "$(tail -1 Gemfile.lock | tr -d ' ')" && \
    bundle install

COPY . .

EXPOSE 3000

CMD ["bash", "-c", "rm -f tmp/pids/server.pid && bin/rails db:prepare && bin/rails server -b 0.0.0.0 -p 3000"]
