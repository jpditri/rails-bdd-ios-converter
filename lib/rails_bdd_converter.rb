require 'rails_bdd_converter/version'
require 'rails_bdd_converter/rails_generator'
require 'rails_bdd_converter/ios_converter'

module RailsBddConverter
  class Error < StandardError; end

  # Main entry point for Rails generation
  def self.generate_rails(specification, output_path: nil)
    RailsBDDPackage.generate(specification, output_path: output_path)
  end

  # Main entry point for iOS conversion
  def self.convert_to_ios(rails_input, output_path: nil)
    IOSBDDConverter.convert(rails_input, output_path: output_path)
  end

  # Generate both Rails and iOS from specification
  def self.generate_full_stack(specification, rails_path: nil, ios_path: nil)
    rails_path ||= './rails_app'
    ios_path ||= './ios_app'

    # Generate Rails app
    puts "🚀 Generating Rails application..."
    generate_rails(specification, output_path: rails_path)

    # Convert to iOS
    puts "\n📱 Converting to iOS application..."
    metadata_file = File.join(rails_path, 'rails_bdd_metadata.json')
    convert_to_ios(metadata_file, output_path: ios_path)

    puts "\n✅ Full stack generation complete!"
    puts "  Rails app: #{rails_path}"
    puts "  iOS app: #{ios_path}"
  end
end