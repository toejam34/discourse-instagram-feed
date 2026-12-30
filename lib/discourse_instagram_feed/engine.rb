# frozen_string_literal: true

module ::DiscourseInstagramFeed
  class Engine < ::Rails::Engine
    engine_name PLUGIN_NAME
    isolate_namespace DiscourseInstagramFeed
    config.autoload_paths << File.join(config.root, "lib")
  end
end
