# frozen_string_literal: true

require_relative "test_helper"
require "stringio"

class HunterTest < Minitest::Test
  def test_ask_reads_one_stripped_line
    out = StringIO.new
    assert_equal "Rex", Hunter.ask("Name? ", input: StringIO.new("  Rex \n"), output: out)
    assert_equal "Name? ", out.string
  end
end
