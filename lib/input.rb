require 'tty-reader'

module Input
  def self.run
    @reader = TTY::Reader.new
    Thread.new {
      loop {
        case @reader.read_keypress
        when 'q'
          exit 0
        when 'e' then LEVELS.current_field.reveal expect_mine: true
        when ' ' then LEVELS.current_field.reveal expect_mine: false
        when "\e[A" then PLAYER.position.up
        when "\e[B" then PLAYER.position.down
        when "\e[C" then PLAYER.position.right
        when "\e[D" then PLAYER.position.left
        end
        sleep 0.1
      }
    }
  end
end
