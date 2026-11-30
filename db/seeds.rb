# frozen_string_literal: true

class Seeds
  attr_reader :packs

  def initialize
    path = Rails.root.join('lib', 'cards', 'cah-all-full-pretty.json')
    @packs = JSON.parse(File.read(path))
  end

  def import
    packs.each do |pack_data|
      # Keep official CAH packs (or remove this line to import all 427 packs)
      # next unless pack_data['official'] || pack_data['name'].to_s.start_with?('Cards Against Humanity')

      pack = Pack.where(name: pack_data['name']).first_or_create!

      Array(pack_data['white']).each do |card|
        break if Rails.env.test? && WhiteCard.count >= 30

        text = card.is_a?(Hash) ? card['text'] : card
        next if text.blank?

        WhiteCard.where(text: text).first_or_create!(pack: pack)
      end

      Array(pack_data['black']).each do |card|
        break if Rails.env.test? && BlackCard.count >= 10
        next unless card.is_a?(Hash)
        next if card['pick'].to_i > 1 || card['text'].blank?

        BlackCard.where(text: card['text']).first_or_create!(pack: pack)
      end
    end
  end
end

Seeds.new.import
