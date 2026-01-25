class ShortUrl::CodeGenerator
  extend Dry::Initializer[undefined: false]

  option :size, default: proc { 6 }

  def call
    Nanoid.generate(size:)
  end
end
