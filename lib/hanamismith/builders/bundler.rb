# frozen_string_literal: true

require "refinements/struct"

module Hanamismith
  module Builders
    # Builds project skeleton with Gemfile configuration.
    class Bundler < Rubysmith::Builders::Bundler
      using Refinements::Struct

      def call
        super

        %i[
          groups
          hanami
          main
          persistence
          quality
          development
          development_cli
          development_test
          test
        ].each { __send__ :"insert_#{it}" }

        remove_zeitwerk
        true
      end

      private

      def insert_groups
        return unless settings.build_minimum

        with_template.append <<~CONTENT

          group :development do
          end

          group :test do
          end
        CONTENT
      end

      def insert_hanami
        with_template.insert_after "source", <<~CONTENT.strip
          gem "hanami", "~> 3.1"
          gem "hanami-action", "~> 3.1"
          gem "hanami-assets", "~> 3.1"
          gem "hanami-db", "~> 3.1"
          gem "hanami-mailer", "~> 3.1"
          gem "hanami-router", "~> 3.1"
          gem "hanami-view", "~> 3.1"
        CONTENT
      end

      def insert_main
        with_template.insert_after "source", <<~CONTENT
          gem "cogger", "~> 2.4"
          gem "core", "~> 3.4"
          gem "dry-schema", "~> 1.16"
          gem "dry-types", "~> 1.9"
          gem "dry-validation", "~> 1.11"
          gem "htmx", "~> 4.0"
          gem "i18n", "~> 1.15"
          gem "puma", "~> 8.0"
          gem "rack-attack", "~> 6.8"
        CONTENT
      end

      def insert_persistence
        with_template.insert_after "source", <<~CONTENT

          gem "pg", "~> 1.6", force_ruby_platform: true
          gem "rom", "~> 5.4"
          gem "rom-sql", "~> 3.7"
          gem "sequel", "~> 5.106"
        CONTENT
      end

      def insert_quality
        with_template.insert_after(/group :quality/, %(  gem "rubocop-sequel", "~> 0.4"\n))
      end

      def insert_development
        with_template.insert_after(/group :development do/, <<~CONTENT.gsub("gem", "  gem"))
          gem "hanami-webconsole", "~> 3.1"
          gem "localhost", "~> 1.8"
        CONTENT
      end

      def insert_development_cli
        with_template.insert_before(/group :test/, <<~CONTENT)
          group :development, :cli do
            gem "hanami-reloader", "~> 3.1"
          end

        CONTENT
      end

      def insert_development_test
        with_template.insert_before(/group :test/, <<~CONTENT)
          group :development, :test do
            gem "dotenv", "~> 3.2"
          end

        CONTENT
      end

      def insert_test
        with_template.insert_after(/group :test/, <<~CONTENT.gsub("gem", "  gem"))
          gem "capybara", "~> 3.40"
          gem "capybara-validate_html5", "~> 2.1"
          gem "cuprite", "~> 1.0"
          gem "database_cleaner-sequel", "~> 2.0"
          gem "launchy", "~> 3.1"
          gem "rack-test", "~> 2.2"
          gem "rom-factory", "~> 0.13"
        CONTENT
      end

      def remove_zeitwerk = with_template.replace(/.+zeitwerk.+\n\n/, "\n")

      def with_template
        builder.call settings.with(template_path: "%project_name%/Gemfile.erb")
      end
    end
  end
end
