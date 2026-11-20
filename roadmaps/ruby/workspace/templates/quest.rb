# Quest: none
# Start a quest with: ./q new <rank> <id>

# frozen_string_literal: true

# Describe what this quest builds in one line.

def main
  puts "Hello, hunter."
end

main if $PROGRAM_NAME == __FILE__

# Tests live next to the code. ./q test loads this file with Minitest and runs them.
if defined?(Minitest::Test)
  class QuestTest < Minitest::Test
    def test_main_greets
      assert_output(/hunter/) { main }
    end
  end
end
