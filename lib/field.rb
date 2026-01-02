# frozen_string_literal: true

require 'tui'

require_relative 'dot'

class Field
  def initialize
    @array = FIELD_SIZE.collect { |x|
      FIELD_SIZE.collect { |y|
        Dot.new x:, y:, has_mine: rand(0...(1.0 / MINES_PROB).to_i).zero?
      }
    }

    each_dot { |dot|
      dot.num_mines_around = each_dot_around(dot).select(&:has_mine).size unless dot.has_mine
    }

    PLAYER.set_goal mines_total:
  end

  def each_dot
    @array.inject([]) { |sum, el| sum + el }.each { |dot| yield dot if block_given? }
  end

  def each_dot_around dot
    dots = []
    [[1, -1], [1, 0], [1, 1], [0, -1], [0, 1], [-1, -1], [-1, 0], [-1, 1]].each { |dxy|
      (dx, dy) = dxy
      neigh = get_dot(x: dot.x + dx, y: dot.y + dy)
      dots << neigh unless neigh.nil?
    }
    dots.each { |d| yield d if block_given? }
  end

  def get_dot x:, y:
    return nil if x.negative? || y.negative?

    @array.at(x)&.at(y)
  end

  def to_block
    Tui::Block.row(
      Tui::Block.column('', *@array.size.times).h_pad!(1),
      Tui::Block.column(
        @array.size.times.inject('') { |acc, n| "#{acc}#{n} " },
        *@array.collect { |line|
          line.inject('') { |acc, dot| acc + (dot.overlayed_by PLAYER.position).to_char }
        }
      )
    )
  end

  def mines_revealed
    each_dot.select { |d| d.is_revealed && d.has_mine }.count
  end

  def mines_total
    each_dot.select(&:has_mine).count
  end

  def no_mines_left?
    each_dot { |dot| return false if dot.has_mine && !dot.is_revealed }
    true
  end

  def revealed?
    each_dot { |dot| return false unless dot.is_revealed }
    true
  end

  def reveal dot: nil, expect_mine: false
    dot ||= get_dot(x: PLAYER.position.x, y: PLAYER.position.y)

    return if dot.is_revealed

    dot.is_revealed = true
    if dot.has_mine
      if expect_mine
        PLAYER.collect_mine
        if PLAYER.goal_reached?
          Interface.push_message Tui::Block.column(
            'You have found enough mines!',
            'It is time to return to return to the flagship!',
            'MISSION COMPLETE'
          )
          exit 0
        end
      else
        PLAYER.damage
        if PLAYER.alive?
          Interface.push_message Tui::Block.column(
            'Mine blows under your feet ...',
            '  a huge piece of armor flies away, you thanked The Emperor.'
          )
          return
        else
          Interface.push_message Tui::Block.column(
            'You are torn apart by a mine',
            '... last thing you see is another drop bot piercing clouds'
          )
          exit 1
        end
      end
    else
      if expect_mine
        Interface.push_message Tui::Block.column(
          'You dug the ground for the whole day ...',
          'Now it is a field on the other side of the planet',
          '  let\'s look around'
        )
        LEVELS.next
      elsif dot.num_mines_around.zero?
        each_dot_around(dot) { |neigh| reveal(dot: neigh) }
      end
    end

    if revealed?
      if PLAYER.goal_reached?
        Interface.push_message Tui::Block.column(
          'You have found enough mines!',
          'It is time to return to return to the flagship!',
          'MISSION COMPLETE'
        )
      else
        Interface.push_message Tui::Block.column(
          'You briefly looked through your backpack, there are not enough mines ...',
          ' ... and nowhere to get them',
          'You\'re flying away on the jetpack back to your spacecraft',
          'MISSION FAILED'
        )
      end
      exit 0
    end
  end
end
