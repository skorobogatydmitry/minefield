# frozen_string_literal: true

# Prepared parts of the TUI

module Interface
  FPS = 30
  NOTE = Tui::Block.column(
    'Brochure in your pocket says:',
    '* Arrows to navigate',
    '* Space to dig the place',
    '* e to claim a mine',
    '* q to quit the mission',
    align: :left
  ).h_pad!(1)

  @message = nil
  @message_counter = 0

  def self.message
    result = @message || []
    @message_counter += 1
    if @message_counter >= FPS * 5 # 5 sec
      @message = nil
      @message_counter = 0
    end
    Tui::Block.column(*result, align: :left).fit!(width: 70, height: 4, fill: true).box!
  end

  def self.push_message new_msg
    @message = new_msg
    @message_counter = 0
    sleep 1 # let interface to show the message
  end
end
