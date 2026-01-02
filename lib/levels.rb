# frozen_string_literal: true

require_relative 'field'

class Levels
  def initialize
    @fields = [Field.new]
    @cuurrent_field = 0
  end

  def next
    @cuurrent_field += 1
    @fields.push Field.new if @cuurrent_field >= @fields.size
    current_field
  end

  def current_field
    @fields[@cuurrent_field]
  end
end
