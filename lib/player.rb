# frozen_string_literal: true

require 'tui'

# palyer's attributes
class Player
  attr_reader :hp, :position

  def initialize
    @hp = 2
    @position = Cursor.new
    @mines = 0
  end

  def alive?
    @hp.positive?
  end

  def collect_mine
    @mines += 1
  end

  def damage
    @hp -= 1
  end

  def to_block
    Tui::Block.column(
      "🪖 Emperor's proud son",
      "#{alive? ? '🛡' : '☠'}  armor #{@hp}",
      "🛠  inventory",
      "  💣: #{@mines}",
      "⚑ objective: #{@goal} 💣",
      align: :left
    ).h_pad!(1).box!
  end

  def set_goal mines_total:
    @goal ||= mines_total - @hp + 3
  end

  def goal_reached?
    @mines >= @goal
  end
end
