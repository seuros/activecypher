# frozen_string_literal: true

require 'test_helper'
require 'open3'

class RailtieBootTest < ActiveSupport::TestCase
  DUMMY_ROOT = File.expand_path('dummy', __dir__)

  BOOT_SCRIPT = <<~'RUBY'
    require File.join(ENV.fetch('DUMMY_ROOT'), 'config/application')
    Rails.application.initialize!

    base_loaded_at_boot = ActiveCypher.autoload?(:Base).nil?
    pools = %i[primary neo4j].index_with { |name| ActiveCypher::Base.connection_handler.pool(name).class.name }
    puts JSON.generate(base_loaded_at_boot: base_loaded_at_boot, pools: pools)
  RUBY

  test 'a non-eager boot leaves ActiveCypher::Base unloaded and registers pools when it loads' do
    env = { 'RAILS_ENV' => 'development', 'DUMMY_ROOT' => DUMMY_ROOT }
    stdout, stderr, status = Open3.capture3(env, RbConfig.ruby, '-e', BOOT_SCRIPT, chdir: DUMMY_ROOT)
    assert_predicate status, :success?, "boot failed:\n#{stderr}"

    result = JSON.parse(stdout.lines.last)
    refute result['base_loaded_at_boot'], 'ActiveCypher::Base (ActiveModel) loaded during boot'
    assert_equal({ 'primary' => 'ActiveCypher::ConnectionPool', 'neo4j' => 'ActiveCypher::ConnectionPool' }, result['pools'])
  end
end
