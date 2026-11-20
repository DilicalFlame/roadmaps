# frozen_string_literal: true

require_relative "hunter/version"

# Helpers you wrote twice live here, each with a comment and a test in test/.
module Hunter
  module_function

  # Ask a question on standard output and return the stripped answer.
  def ask(prompt, input: $stdin, output: $stdout)
    output.print(prompt)
    input.gets&.strip
  end
end
