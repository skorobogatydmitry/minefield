#!/usr/bin/env ruby
# frozen_string_literal: true

require 'tui'

require_relative 'lib/cursor'
require_relative 'lib/player'
require_relative 'lib/field'
require_relative 'lib/levels'
require_relative 'lib/input'
require_relative 'lib/interface'

FIELD_SIZE = 0...10 # can't be > 10
MINES_PROB = 0.1

PLAYER = Player.new
LEVELS = Levels.new

tui = Tui.run Tui::Layout.new {
  Tui::Block.column(
    Tui::Block.row(
      LEVELS.current_field.to_block.h_pad!(1).box!,
      Tui::Block.column(
        Interface::NOTE,
        PLAYER.to_block
      ).box!,
      align: :top
    ),
    Interface.message,
    # align: :left
  )
}, Tui::Settings.new(window_size: { width: 100, height: 50 }, target_fps: Interface::FPS)

Input.run.join

tui.kill
