# Rails BDD to iOS Converter

A powerful Ruby gem that generates complete Rails applications using BDD/TDD principles and converts them to native iOS applications with SwiftUI.

## Features

### Rails Generator
- 🚀 Generate complete Rails applications from simple descriptions
- 🔐 Built-in Devise authentication with role-based access control
- 📊 Automatic database design with migrations
- 🧪 Comprehensive test coverage (RSpec & Cucumber)
- 🌐 RESTful API with JWT authentication
- 🔍 Search, filtering, and pagination
- 📝 Full CRUD operations for all entities

### iOS Converter
- 📱 Convert Rails apps to native iOS with SwiftUI
- 💾 Core Data models matching Rails entities
- 🏗️ MVVM architecture with Combine framework
- 🔐 Keychain-based secure authentication
- 🌐 Complete networking layer for API integration
- 🧪 XCTest unit and UI tests
- 📦 Swift Package Manager support

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'rails_bdd_converter'
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install rails_bdd_converter
```

## Usage

### Generate a Rails Application

From a simple description:

```ruby
require 'rails_bdd_converter'

RailsBddConverter.generate_rails(
  "E-commerce platform with products, orders, and inventory management"
)
```

From a detailed specification:

```ruby
spec = {
  name: "MyStore",
  description: "E-commerce platform",
  entities: [
    {
      name: "product",
      attributes: {
        name: :string,
        price: :decimal,
        quantity: :integer
      }
    },
    {
      name: "order",
      attributes: {
        total: :decimal,
        status: :string
      }
    }
  ],
  relationships: [
    { from: "user", to: "order", type: "has_many" },
    { from: "order", to: "product", type: "has_many" }
  ]
}

RailsBddConverter.generate_rails(spec, output_path: "./my_store")
```

### Convert to iOS Application

```ruby
# Convert from Rails metadata
RailsBddConverter.convert_to_ios(
  "./my_store/rails_bdd_metadata.json",
  output_path: "./MyStoreIOS"
)

# Or convert directly from Rails project
RailsBddConverter.convert_to_ios(
  "./my_store",
  output_path: "./MyStoreIOS"
)
```

### Generate Full Stack (Rails + iOS)

```ruby
RailsBddConverter.generate_full_stack(
  "Recipe sharing platform with social features",
  rails_path: "./recipe_rails",
  ios_path: "./RecipeIOS"
)
```

## Command Line Interface

### Generate Rails App

```bash
rails-bdd-generator -s "Your app description" -o ./output_path
```

### Convert to iOS

```bash
rails-to-ios -i ./rails_app -o ./ios_app
```

### Generate Both

```bash
rails-bdd-fullstack -s "Your app description" -r ./rails_app -i ./ios_app
```

## Examples

### 1. Task Management System

```ruby
RailsBddConverter.generate_rails(
  "Task management system with projects, tasks, and team collaboration"
)
```

This generates:
- User authentication with team roles
- Project and Task models with relationships
- Collaborative features
- Full test coverage
- API endpoints

### 2. Inventory Management

```ruby
spec = {
  name: "InventoryPro",
  entities: ["product", "supplier", "warehouse", "stock_movement"],
  business_rules: [
    "Track stock levels across warehouses",
    "Automatic reorder points",
    "Supplier management"
  ]
}

RailsBddConverter.generate_full_stack(spec)
```

### 3. Social Media Platform

```ruby
RailsBddConverter.generate_rails({
  description: "Social platform with posts, comments, and follows",
  api: { enabled: true, version: "v2" }
})
```

## Generated Rails Structure

```
rails_app/
├── app/
│   ├── controllers/
│   │   ├── api/v1/
│   │   └── application_controller.rb
│   ├── models/
│   ├── views/
│   └── services/
├── config/
│   └── routes.rb
├── db/
│   └── migrate/
├── features/
│   ├── step_definitions/
│   └── support/
├── spec/
│   ├── models/
│   ├── controllers/
│   └── requests/
├── Gemfile
└── README.md
```

## Generated iOS Structure

```
ios_app/
├── Models/
│   ├── CoreData/
│   └── User.swift
├── Views/
│   ├── Screens/
│   └── Components/
├── ViewModels/
├── Services/
│   ├── API/
│   └── Storage/
├── Tests/
│   ├── Unit/
│   └── UI/
├── Package.swift
└── README.md
```

## Requirements

### For Rails Generation
- Ruby 2.7+
- Rails 7.0+
- PostgreSQL

### For iOS Apps
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

## Configuration

Create a `.rails-bdd-config.yml` file:

```yaml
rails:
  ruby_version: "3.0.0"
  database: postgresql
  test_framework: rspec
  features: cucumber

ios:
  min_ios_version: "15.0"
  swift_version: "5.7"
  ui_framework: swiftui
  architecture: mvvm
```

## Testing

Run the test suite:

```bash
bundle exec rspec
```

## Contributing

1. Fork it
2. Create your feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Create a new Pull Request

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Support

- 📧 Email: support@rails-bdd-converter.com
- 💬 Discord: [Join our community](https://discord.gg/rails-bdd)
- 📖 Documentation: [Full docs](https://docs.rails-bdd-converter.com)

## Acknowledgments

Built with ❤️ using:
- Rails for web framework
- SwiftUI for iOS UI
- Cucumber for BDD
- RSpec for testing

## Roadmap

- [ ] Android converter
- [ ] React Native converter
- [ ] Flutter converter
- [ ] GraphQL API support
- [ ] Microservices architecture
- [ ] Docker containerization
- [ ] CI/CD pipeline generation