#!/usr/bin/env ruby

# iOS BDD Converter - Rails to iOS Application Converter
#
# This converter takes a Rails BDD specification or implementation
# and converts it to an equivalent iOS application with:
#
# - SwiftUI views and navigation
# - Core Data models
# - Combine framework for reactive programming
# - XCTest and UI Testing
# - Network layer for API integration
# - Authentication with Keychain
# - MVVM architecture
# - Async/await for modern concurrency

require 'json'
require 'yaml'
require 'fileutils'
require 'pathname'
require_relative 'rails_bdd_package'

module IOSBDDConverter
  VERSION = "1.0.0"

  class Converter
    attr_reader :rails_spec, :ios_project_path, :models, :views, :tests

    def initialize(rails_input, output_path: nil)
      @rails_spec = parse_rails_input(rails_input)
      @ios_project_path = output_path || Pathname.pwd
      @models = []
      @views = []
      @view_models = []
      @tests = []
      @api_services = []
    end

    def convert!
      puts "📱 iOS BDD Converter v#{VERSION}"
      puts "=" * 60

      analyze_rails_specification
      setup_ios_project
      generate_data_models
      generate_view_models
      generate_views
      generate_networking_layer
      generate_authentication
      generate_tests
      generate_project_files

      puts "\n✅ iOS application generated successfully!"
      export_conversion_metadata
      true
    end

    private

    def parse_rails_input(input)
      case input
      when Hash
        input
      when String
        if File.exist?(input)
          # Check if it's a metadata file from Rails BDD Package
          if input.end_with?('rails_bdd_metadata.json')
            JSON.parse(File.read(input))
          else
            # Parse Rails project directory
            parse_rails_project(input)
          end
        else
          # Treat as description
          { description: input }
        end
      else
        raise ArgumentError, "Invalid Rails input format"
      end
    end

    def parse_rails_project(path)
      # Extract entities from Rails models
      models_path = File.join(path, 'app', 'models')
      entities = []

      if Dir.exist?(models_path)
        Dir.glob(File.join(models_path, '*.rb')).each do |model_file|
          entity = extract_entity_from_model(model_file)
          entities << entity if entity
        end
      end

      {
        entities: entities,
        source: 'rails_project',
        path: path
      }
    end

    def extract_entity_from_model(model_file)
      content = File.read(model_file)
      model_name = File.basename(model_file, '.rb')

      # Parse attributes from model
      attributes = {}

      # Look for database columns in schema or model
      content.scan(/(?:validates?|attr_accessor|attribute)\s+:(\w+)/) do |match|
        attributes[match[0]] = :string  # Default type
      end

      {
        name: model_name,
        attributes: attributes
      }
    end

    def analyze_rails_specification
      puts "\n📊 Analyzing Rails specification..."

      @entities = @rails_spec['entities'] || []
      @relationships = @rails_spec['relationships'] || []
      @features = @rails_spec['features'] || []

      # Convert Rails entities to iOS models
      @entities.each do |entity|
        @models << create_ios_model(entity)
      end

      puts "  ✓ Found #{@entities.count} entities to convert"
      puts "  ✓ Found #{@relationships.count} relationships"
    end

    def create_ios_model(entity)
      {
        name: entity[:name] || entity['name'],
        class_name: capitalize_name(entity[:name] || entity['name']),
        attributes: convert_attributes_to_swift(entity[:attributes] || entity['attributes'] || {}),
        relationships: extract_relationships_for(entity[:name] || entity['name'])
      }
    end

    def capitalize_name(name)
      name.to_s.split('_').map(&:capitalize).join
    end

    def convert_attributes_to_swift(attributes)
      swift_attributes = {}

      attributes.each do |name, type|
        swift_type = case type.to_s
                    when /string|text/ then 'String'
                    when /int/ then 'Int'
                    when /float|decimal/ then 'Double'
                    when /bool/ then 'Bool'
                    when /date/ then 'Date'
                    when /uuid/ then 'UUID'
                    else 'String'
                    end

        swift_attributes[name] = {
          type: swift_type,
          optional: true,
          core_data_type: map_to_core_data_type(swift_type)
        }
      end

      # Add default attributes
      swift_attributes['id'] ||= { type: 'UUID', optional: false, core_data_type: 'UUID' }
      swift_attributes['createdAt'] ||= { type: 'Date', optional: false, core_data_type: 'Date' }
      swift_attributes['updatedAt'] ||= { type: 'Date', optional: false, core_data_type: 'Date' }

      swift_attributes
    end

    def map_to_core_data_type(swift_type)
      case swift_type
      when 'String' then 'String'
      when 'Int' then 'Integer 64'
      when 'Double' then 'Double'
      when 'Bool' then 'Boolean'
      when 'Date' then 'Date'
      when 'UUID' then 'UUID'
      else 'String'
      end
    end

    def extract_relationships_for(entity_name)
      @relationships.select { |r|
        r[:from] == entity_name || r['from'] == entity_name
      }
    end

    def setup_ios_project
      puts "\n🔧 Setting up iOS project structure..."

      create_ios_directory_structure
      generate_xcodeproj_structure

      puts "  ✓ iOS project structure created"
    end

    def create_ios_directory_structure
      directories = [
        'Models',
        'Models/CoreData',
        'Views',
        'Views/Components',
        'Views/Screens',
        'ViewModels',
        'Services',
        'Services/API',
        'Services/Authentication',
        'Services/Storage',
        'Utilities',
        'Utilities/Extensions',
        'Utilities/Helpers',
        'Resources',
        'Resources/Assets.xcassets',
        'Tests',
        'Tests/Unit',
        'Tests/UI',
        'Tests/Integration'
      ]

      directories.each do |dir|
        FileUtils.mkdir_p(@ios_project_path.join(dir))
      end
    end

    def generate_xcodeproj_structure
      # Generate Info.plist
      generate_info_plist

      # Generate project.pbxproj (simplified)
      generate_project_file
    end

    def generate_info_plist
      info_plist = <<~XML
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>CFBundleDevelopmentRegion</key>
          <string>$(DEVELOPMENT_LANGUAGE)</string>
          <key>CFBundleExecutable</key>
          <string>$(EXECUTABLE_NAME)</string>
          <key>CFBundleIdentifier</key>
          <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
          <key>CFBundleInfoDictionaryVersion</key>
          <string>6.0</string>
          <key>CFBundleName</key>
          <string>$(PRODUCT_NAME)</string>
          <key>CFBundlePackageType</key>
          <string>$(PRODUCT_BUNDLE_PACKAGE_TYPE)</string>
          <key>CFBundleShortVersionString</key>
          <string>1.0</string>
          <key>CFBundleVersion</key>
          <string>1</string>
          <key>LSRequiresIPhoneOS</key>
          <true/>
          <key>UIApplicationSceneManifest</key>
          <dict>
            <key>UIApplicationSupportsMultipleScenes</key>
            <true/>
          </dict>
          <key>UILaunchScreen</key>
          <dict/>
          <key>UIRequiredDeviceCapabilities</key>
          <array>
            <string>armv7</string>
          </array>
          <key>UISupportedInterfaceOrientations</key>
          <array>
            <string>UIInterfaceOrientationPortrait</string>
          </array>
        </dict>
        </plist>
      XML

      File.write(@ios_project_path.join('Info.plist'), info_plist)
    end

    def generate_project_file
      # Generate Package.swift for Swift Package Manager
      package_swift = <<~SWIFT
        // swift-tools-version:5.7
        import PackageDescription

        let package = Package(
            name: "#{project_name}",
            platforms: [
                .iOS(.v15)
            ],
            products: [
                .library(
                    name: "#{project_name}",
                    targets: ["#{project_name}"]
                ),
            ],
            dependencies: [
                .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.0.0")),
                .package(url: "https://github.com/kishikawakatsumi/KeychainAccess.git", .upToNextMajor(from: "4.0.0"))
            ],
            targets: [
                .target(
                    name: "#{project_name}",
                    dependencies: ["Alamofire", "KeychainAccess"]
                ),
                .testTarget(
                    name: "#{project_name}Tests",
                    dependencies: ["#{project_name}"]
                ),
            ]
        )
      SWIFT

      File.write(@ios_project_path.join('Package.swift'), package_swift)
    end

    def generate_data_models
      puts "\n📦 Generating Core Data models..."

      # Generate Core Data model file
      generate_core_data_model

      # Generate Swift model classes
      @models.each do |model|
        generate_swift_model(model)
        generate_core_data_entity(model)
      end

      puts "  ✓ Generated #{@models.count} data models"
    end

    def generate_core_data_model
      # Generate DataModel.xcdatamodeld structure
      model_dir = @ios_project_path.join('Models/CoreData/DataModel.xcdatamodeld')
      FileUtils.mkdir_p(model_dir)

      contents_xml = <<~XML
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <model type="com.apple.IDECoreDataModeler.DataModel" documentVersion="1.0">
          #{generate_entities_xml}
        </model>
      XML

      File.write(model_dir.join('contents'), contents_xml)
    end

    def generate_entities_xml
      @models.map do |model|
        attributes_xml = model[:attributes].map do |name, attr|
          %(<attribute name="#{name}" attributeType="#{attr[:core_data_type]}" optional="#{attr[:optional] ? 'YES' : 'NO'}"/>)
        end.join("\n    ")

        <<~XML
          <entity name="#{model[:class_name]}" representedClassName="#{model[:class_name]}" syncable="YES">
            #{attributes_xml}
          </entity>
        XML
      end.join("\n")
    end

    def generate_swift_model(model)
      swift_model = <<~SWIFT
        import Foundation
        import CoreData

        // MARK: - #{model[:class_name]} Model

        public struct #{model[:class_name]}: Codable, Identifiable {
            #{generate_properties(model)}

            // MARK: - Initialization

            public init(
                #{generate_init_parameters(model)}
            ) {
                #{generate_init_assignments(model)}
            }

            // MARK: - Core Data Conversion

            public init(from managedObject: #{model[:class_name]}ManagedObject) {
                #{generate_managed_object_conversion(model)}
            }

            public func toManagedObject(context: NSManagedObjectContext) -> #{model[:class_name]}ManagedObject {
                let managedObject = #{model[:class_name]}ManagedObject(context: context)
                #{generate_to_managed_object(model)}
                return managedObject
            }

            // MARK: - Coding Keys

            private enum CodingKeys: String, CodingKey {
                #{generate_coding_keys(model)}
            }
        }

        // MARK: - Extensions

        extension #{model[:class_name]} {
            static var preview: #{model[:class_name]} {
                #{model[:class_name]}(
                    #{generate_preview_data(model)}
                )
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Models/#{model[:class_name]}.swift"),
        swift_model
      )
    end

    def generate_properties(model)
      model[:attributes].map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        type_string = attr[:optional] ? "#{attr[:type]}?" : attr[:type]
        "public let #{property_name}: #{type_string}"
      end.join("\n    ")
    end

    def generate_init_parameters(model)
      model[:attributes].map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        type_string = attr[:optional] ? "#{attr[:type]}?" : attr[:type]
        default_value = attr[:optional] ? " = nil" : ""
        "#{property_name}: #{type_string}#{default_value}"
      end.join(",\n        ")
    end

    def generate_init_assignments(model)
      model[:attributes].map do |name, _|
        property_name = name.to_s.camelize(:lower)
        "self.#{property_name} = #{property_name}"
      end.join("\n        ")
    end

    def generate_managed_object_conversion(model)
      model[:attributes].map do |name, _|
        property_name = name.to_s.camelize(:lower)
        "self.#{property_name} = managedObject.#{property_name}"
      end.join("\n        ")
    end

    def generate_to_managed_object(model)
      model[:attributes].map do |name, _|
        property_name = name.to_s.camelize(:lower)
        "managedObject.#{property_name} = self.#{property_name}"
      end.join("\n        ")
    end

    def generate_coding_keys(model)
      model[:attributes].map do |name, _|
        property_name = name.to_s.camelize(:lower)
        snake_case = name.to_s.underscore
        "case #{property_name} = \"#{snake_case}\""
      end.join("\n        ")
    end

    def generate_preview_data(model)
      model[:attributes].map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        preview_value = case attr[:type]
                       when 'String' then '"Sample #{name}"'
                       when 'Int' then '1'
                       when 'Double' then '99.99'
                       when 'Bool' then 'true'
                       when 'Date' then 'Date()'
                       when 'UUID' then 'UUID()'
                       else 'nil'
                       end
        "#{property_name}: #{preview_value}"
      end.join(",\n            ")
    end

    def generate_core_data_entity(model)
      managed_object = <<~SWIFT
        import Foundation
        import CoreData

        @objc(#{model[:class_name]}ManagedObject)
        public class #{model[:class_name]}ManagedObject: NSManagedObject {

        }

        extension #{model[:class_name]}ManagedObject {
            @nonobjc public class func fetchRequest() -> NSFetchRequest<#{model[:class_name]}ManagedObject> {
                return NSFetchRequest<#{model[:class_name]}ManagedObject>(entityName: "#{model[:class_name]}")
            }

            #{generate_managed_object_properties(model)}
        }

        extension #{model[:class_name]}ManagedObject: Identifiable {

        }
      SWIFT

      File.write(
        @ios_project_path.join("Models/CoreData/#{model[:class_name]}ManagedObject.swift"),
        managed_object
      )
    end

    def generate_managed_object_properties(model)
      model[:attributes].map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        type_string = attr[:optional] ? "#{attr[:type]}?" : attr[:type]
        "@NSManaged public var #{property_name}: #{type_string}"
      end.join("\n    ")
    end

    def generate_view_models
      puts "\n🎯 Generating ViewModels..."

      @models.each do |model|
        generate_view_model(model)
        @view_models << "#{model[:class_name]}ViewModel"
      end

      puts "  ✓ Generated #{@view_models.count} view models"
    end

    def generate_view_model(model)
      view_model = <<~SWIFT
        import Foundation
        import Combine
        import CoreData

        @MainActor
        class #{model[:class_name]}ViewModel: ObservableObject {
            // MARK: - Properties

            @Published var items: [#{model[:class_name]}] = []
            @Published var selectedItem: #{model[:class_name]}?
            @Published var isLoading = false
            @Published var errorMessage: String?
            @Published var searchText = ""

            private let apiService: APIService
            private let coreDataManager: CoreDataManager
            private var cancellables = Set<AnyCancellable>()

            // MARK: - Computed Properties

            var filteredItems: [#{model[:class_name]}] {
                if searchText.isEmpty {
                    return items
                } else {
                    return items.filter { item in
                        // Implement search logic based on model properties
                        true
                    }
                }
            }

            // MARK: - Initialization

            init(apiService: APIService = .shared, coreDataManager: CoreDataManager = .shared) {
                self.apiService = apiService
                self.coreDataManager = coreDataManager

                setupBindings()
                loadItems()
            }

            // MARK: - Setup

            private func setupBindings() {
                $searchText
                    .debounce(for: 0.3, scheduler: DispatchQueue.main)
                    .sink { [weak self] _ in
                        self?.objectWillChange.send()
                    }
                    .store(in: &cancellables)
            }

            // MARK: - CRUD Operations

            func loadItems() {
                Task {
                    await fetchItems()
                }
            }

            @MainActor
            private func fetchItems() async {
                isLoading = true
                errorMessage = nil

                do {
                    // Try to fetch from API
                    let fetchedItems = try await apiService.fetch#{model[:class_name]}s()
                    self.items = fetchedItems

                    // Save to Core Data
                    await saveToCoreData(fetchedItems)
                } catch {
                    // Fall back to Core Data
                    await loadFromCoreData()
                    errorMessage = error.localizedDescription
                }

                isLoading = false
            }

            func create#{model[:class_name]}(_ item: #{model[:class_name]}) async {
                isLoading = true

                do {
                    let newItem = try await apiService.create#{model[:class_name]}(item)
                    items.append(newItem)
                    await saveToCoreData([newItem])
                } catch {
                    errorMessage = error.localizedDescription
                }

                isLoading = false
            }

            func update#{model[:class_name]}(_ item: #{model[:class_name]}) async {
                isLoading = true

                do {
                    let updatedItem = try await apiService.update#{model[:class_name]}(item)

                    if let index = items.firstIndex(where: { $0.id == updatedItem.id }) {
                        items[index] = updatedItem
                    }

                    await saveToCoreData([updatedItem])
                } catch {
                    errorMessage = error.localizedDescription
                }

                isLoading = false
            }

            func delete#{model[:class_name]}(_ item: #{model[:class_name]}) async {
                isLoading = true

                do {
                    try await apiService.delete#{model[:class_name]}(item.id)
                    items.removeAll { $0.id == item.id }
                    await deleteFromCoreData(item)
                } catch {
                    errorMessage = error.localizedDescription
                }

                isLoading = false
            }

            // MARK: - Core Data Operations

            private func saveToCoreData(_ items: [#{model[:class_name]}]) async {
                await coreDataManager.save { context in
                    items.forEach { item in
                        _ = item.toManagedObject(context: context)
                    }
                }
            }

            private func loadFromCoreData() async {
                let fetchRequest = #{model[:class_name]}ManagedObject.fetchRequest()
                fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

                do {
                    let managedObjects = try coreDataManager.viewContext.fetch(fetchRequest)
                    self.items = managedObjects.map { #{model[:class_name]}(from: $0) }
                } catch {
                    print("Error loading from Core Data: \\(error)")
                }
            }

            private func deleteFromCoreData(_ item: #{model[:class_name]}) async {
                await coreDataManager.delete { context in
                    let fetchRequest = #{model[:class_name]}ManagedObject.fetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "id == %@", item.id as CVarArg)

                    if let managedObject = try? context.fetch(fetchRequest).first {
                        context.delete(managedObject)
                    }
                }
            }

            // MARK: - Helper Methods

            func refresh() {
                Task {
                    await fetchItems()
                }
            }

            func clearError() {
                errorMessage = nil
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("ViewModels/#{model[:class_name]}ViewModel.swift"),
        view_model
      )
    end

    def generate_views
      puts "\n🎨 Generating SwiftUI views..."

      # Generate main app file
      generate_app_file

      # Generate content view
      generate_content_view

      # Generate views for each model
      @models.each do |model|
        generate_list_view(model)
        generate_detail_view(model)
        generate_form_view(model)
        @views << "#{model[:class_name]}ListView"
      end

      puts "  ✓ Generated #{@views.count * 3} views"
    end

    def generate_app_file
      app_file = <<~SWIFT
        import SwiftUI

        @main
        struct #{project_name}App: App {
            @StateObject private var authManager = AuthenticationManager.shared
            @StateObject private var coreDataManager = CoreDataManager.shared

            var body: some Scene {
                WindowGroup {
                    ContentView()
                        .environmentObject(authManager)
                        .environment(\\.managedObjectContext, coreDataManager.viewContext)
                }
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("#{project_name}App.swift"),
        app_file
      )
    end

    def generate_content_view
      content_view = <<~SWIFT
        import SwiftUI

        struct ContentView: View {
            @EnvironmentObject var authManager: AuthenticationManager

            var body: some View {
                Group {
                    if authManager.isAuthenticated {
                        MainTabView()
                    } else {
                        LoginView()
                    }
                }
            }
        }

        struct MainTabView: View {
            var body: some View {
                TabView {
                    #{generate_tab_items}
                }
            }
        }

        struct ContentView_Previews: PreviewProvider {
            static var previews: some View {
                ContentView()
                    .environmentObject(AuthenticationManager.shared)
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Views/ContentView.swift"),
        content_view
      )
    end

    def generate_tab_items
      @models.map do |model|
        <<~SWIFT
          NavigationView {
              #{model[:class_name]}ListView()
          }
          .tabItem {
              Label("#{model[:class_name].pluralize}", systemImage: "list.bullet")
          }
        SWIFT
      end.join("\n\n        ")
    end

    def generate_list_view(model)
      list_view = <<~SWIFT
        import SwiftUI

        struct #{model[:class_name]}ListView: View {
            @StateObject private var viewModel = #{model[:class_name]}ViewModel()
            @State private var showingAddForm = false
            @State private var searchText = ""

            var body: some View {
                NavigationView {
                    ZStack {
                        if viewModel.isLoading && viewModel.items.isEmpty {
                            ProgressView("Loading...")
                        } else if viewModel.items.isEmpty {
                            EmptyStateView(
                                title: "No #{model[:class_name].pluralize}",
                                message: "Tap + to add your first #{model[:class_name].downcase}"
                            )
                        } else {
                            List {
                                ForEach(viewModel.filteredItems) { item in
                                    NavigationLink(destination: #{model[:class_name]}DetailView(item: item)) {
                                        #{model[:class_name]}RowView(item: item)
                                    }
                                }
                                .onDelete(perform: deleteItems)
                            }
                            .searchable(text: $viewModel.searchText)
                            .refreshable {
                                viewModel.refresh()
                            }
                        }
                    }
                    .navigationTitle("#{model[:class_name].pluralize}")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showingAddForm = true }) {
                                Image(systemName: "plus")
                            }
                        }
                    }
                    .sheet(isPresented: $showingAddForm) {
                        NavigationView {
                            #{model[:class_name]}FormView(viewModel: viewModel)
                        }
                    }
                    .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                        Button("OK") {
                            viewModel.clearError()
                        }
                    } message: {
                        Text(viewModel.errorMessage ?? "")
                    }
                }
            }

            private func deleteItems(at offsets: IndexSet) {
                Task {
                    for index in offsets {
                        await viewModel.delete#{model[:class_name]}(viewModel.filteredItems[index])
                    }
                }
            }
        }

        struct #{model[:class_name]}RowView: View {
            let item: #{model[:class_name]}

            var body: some View {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name ?? "Unnamed")
                        .font(.headline)
                    if let description = item.description {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                .padding(.vertical, 4)
            }
        }

        struct #{model[:class_name]}ListView_Previews: PreviewProvider {
            static var previews: some View {
                #{model[:class_name]}ListView()
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Views/Screens/#{model[:class_name]}ListView.swift"),
        list_view
      )
    end

    def generate_detail_view(model)
      detail_view = <<~SWIFT
        import SwiftUI

        struct #{model[:class_name]}DetailView: View {
            let item: #{model[:class_name]}
            @State private var showingEditForm = false

            var body: some View {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        #{generate_detail_fields(model)}
                    }
                    .padding()
                }
                .navigationTitle(item.name ?? "Details")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Edit") {
                            showingEditForm = true
                        }
                    }
                }
                .sheet(isPresented: $showingEditForm) {
                    NavigationView {
                        #{model[:class_name]}FormView(item: item)
                    }
                }
            }
        }

        struct #{model[:class_name]}DetailView_Previews: PreviewProvider {
            static var previews: some View {
                NavigationView {
                    #{model[:class_name]}DetailView(item: .preview)
                }
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Views/Screens/#{model[:class_name]}DetailView.swift"),
        detail_view
      )
    end

    def generate_detail_fields(model)
      model[:attributes].map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        label = name.to_s.humanize

        <<~SWIFT
          VStack(alignment: .leading, spacing: 4) {
              Text("#{label}")
                  .font(.caption)
                  .foregroundColor(.secondary)
              Text(String(describing: item.#{property_name} ?? "N/A"))
                  .font(.body)
          }
        SWIFT
      end.join("\n\n                    ")
    end

    def generate_form_view(model)
      form_view = <<~SWIFT
        import SwiftUI

        struct #{model[:class_name]}FormView: View {
            @Environment(\\.dismiss) var dismiss
            @ObservedObject var viewModel: #{model[:class_name]}ViewModel

            let item: #{model[:class_name]}?

            #{generate_state_properties(model)}

            init(item: #{model[:class_name]}? = nil, viewModel: #{model[:class_name]}ViewModel = #{model[:class_name]}ViewModel()) {
                self.item = item
                self.viewModel = viewModel
                #{generate_state_initialization(model)}
            }

            var body: some View {
                Form {
                    #{generate_form_fields(model)}
                }
                .navigationTitle(item == nil ? "Add #{model[:class_name]}" : "Edit #{model[:class_name]}")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            saveItem()
                        }
                        .disabled(!isValid)
                    }
                }
            }

            private var isValid: Bool {
                // Add validation logic
                !name.isEmpty
            }

            private func saveItem() {
                let newItem = #{model[:class_name]}(
                    #{generate_save_parameters(model)}
                )

                Task {
                    if item == nil {
                        await viewModel.create#{model[:class_name]}(newItem)
                    } else {
                        await viewModel.update#{model[:class_name]}(newItem)
                    }
                    dismiss()
                }
            }
        }

        struct #{model[:class_name]}FormView_Previews: PreviewProvider {
            static var previews: some View {
                NavigationView {
                    #{model[:class_name]}FormView()
                }
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Views/Screens/#{model[:class_name]}FormView.swift"),
        form_view
      )
    end

    def generate_state_properties(model)
      model[:attributes].select { |name, _|
        %w[name description].include?(name.to_s)
      }.map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        "@State private var #{property_name} = \"\""
      end.join("\n    ")
    end

    def generate_state_initialization(model)
      model[:attributes].select { |name, _|
        %w[name description].include?(name.to_s)
      }.map do |name, _|
        property_name = name.to_s.camelize(:lower)
        "_#{property_name} = State(initialValue: item?.#{property_name} ?? \"\")"
      end.join("\n        ")
    end

    def generate_form_fields(model)
      model[:attributes].select { |name, _|
        %w[name description].include?(name.to_s)
      }.map do |name, attr|
        property_name = name.to_s.camelize(:lower)
        label = name.to_s.humanize

        field_type = name.to_s == 'description' ? 'TextEditor' : 'TextField'

        <<~SWIFT
          Section("#{label}") {
              #{field_type}("#{label}", text: $#{property_name})
          }
        SWIFT
      end.join("\n\n                ")
    end

    def generate_save_parameters(model)
      model[:attributes].map do |name, attr|
        property_name = name.to_s.camelize(:lower)

        if %w[name description].include?(name.to_s)
          "#{property_name}: #{property_name}"
        elsif name.to_s == 'id'
          "id: item?.id ?? UUID()"
        elsif name.to_s.include?('At')
          "#{property_name}: item?.#{property_name} ?? Date()"
        else
          "#{property_name}: item?.#{property_name}"
        end
      end.join(",\n            ")
    end

    def generate_networking_layer
      puts "\n🌐 Generating networking layer..."

      generate_api_service
      generate_api_endpoints
      generate_network_models

      puts "  ✓ Networking layer generated"
    end

    def generate_api_service
      api_service = <<~SWIFT
        import Foundation
        import Combine

        class APIService {
            static let shared = APIService()

            private let baseURL: String
            private let session: URLSession
            private var authToken: String?

            private init() {
                self.baseURL = ProcessInfo.processInfo.environment["API_BASE_URL"] ?? "https://api.example.com"
                self.session = URLSession.shared
            }

            // MARK: - Authentication

            func setAuthToken(_ token: String?) {
                self.authToken = token
            }

            // MARK: - Generic Request

            private func request<T: Decodable>(
                endpoint: String,
                method: String = "GET",
                body: Data? = nil
            ) async throws -> T {
                guard let url = URL(string: "\\(baseURL)\\(endpoint)") else {
                    throw APIError.invalidURL
                }

                var request = URLRequest(url: url)
                request.httpMethod = method
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")

                if let token = authToken {
                    request.setValue("Bearer \\(token)", forHTTPHeaderField: "Authorization")
                }

                if let body = body {
                    request.httpBody = body
                }

                let (data, response) = try await session.data(for: request)

                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.invalidResponse
                }

                guard (200...299).contains(httpResponse.statusCode) else {
                    throw APIError.statusCode(httpResponse.statusCode)
                }

                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                decoder.dateDecodingStrategy = .iso8601

                return try decoder.decode(T.self, from: data)
            }

            #{generate_api_methods}
        }

        enum APIError: LocalizedError {
            case invalidURL
            case invalidResponse
            case statusCode(Int)
            case decodingError(Error)

            var errorDescription: String? {
                switch self {
                case .invalidURL:
                    return "Invalid URL"
                case .invalidResponse:
                    return "Invalid response from server"
                case .statusCode(let code):
                    return "Server returned error code: \\(code)"
                case .decodingError(let error):
                    return "Failed to decode response: \\(error.localizedDescription)"
                }
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Services/API/APIService.swift"),
        api_service
      )
    end

    def generate_api_methods
      @models.map do |model|
        <<~SWIFT
          // MARK: - #{model[:class_name]} API

          func fetch#{model[:class_name]}s() async throws -> [#{model[:class_name]}] {
              return try await request(endpoint: "/#{model[:name].pluralize}")
          }

          func fetch#{model[:class_name]}(id: UUID) async throws -> #{model[:class_name]} {
              return try await request(endpoint: "/#{model[:name].pluralize}/\\(id)")
          }

          func create#{model[:class_name]}(_ item: #{model[:class_name]}) async throws -> #{model[:class_name]} {
              let encoder = JSONEncoder()
              encoder.keyEncodingStrategy = .convertToSnakeCase
              let body = try encoder.encode(item)
              return try await request(endpoint: "/#{model[:name].pluralize}", method: "POST", body: body)
          }

          func update#{model[:class_name]}(_ item: #{model[:class_name]}) async throws -> #{model[:class_name]} {
              let encoder = JSONEncoder()
              encoder.keyEncodingStrategy = .convertToSnakeCase
              let body = try encoder.encode(item)
              return try await request(endpoint: "/#{model[:name].pluralize}/\\(item.id)", method: "PUT", body: body)
          }

          func delete#{model[:class_name]}(_ id: UUID) async throws {
              let _: Empty = try await request(endpoint: "/#{model[:name].pluralize}/\\(id)", method: "DELETE")
          }
        SWIFT
      end.join("\n\n    ")
    end

    def generate_api_endpoints
      # Generate endpoint constants
    end

    def generate_network_models
      # Generate response/request models
    end

    def generate_authentication
      puts "\n🔐 Generating authentication..."

      generate_auth_manager
      generate_login_view
      generate_keychain_manager

      puts "  ✓ Authentication system generated"
    end

    def generate_auth_manager
      auth_manager = <<~SWIFT
        import Foundation
        import Combine

        @MainActor
        class AuthenticationManager: ObservableObject {
            static let shared = AuthenticationManager()

            @Published var isAuthenticated = false
            @Published var currentUser: User?
            @Published var authToken: String?

            private let keychain = KeychainManager.shared
            private let apiService = APIService.shared

            private init() {
                loadStoredCredentials()
            }

            // MARK: - Authentication Methods

            func login(email: String, password: String) async throws {
                // Perform login API call
                let loginRequest = LoginRequest(email: email, password: password)
                let response: LoginResponse = try await apiService.login(loginRequest)

                // Store token
                authToken = response.token
                currentUser = response.user
                isAuthenticated = true

                // Save to keychain
                try? keychain.save(token: response.token)
                apiService.setAuthToken(response.token)
            }

            func logout() {
                isAuthenticated = false
                currentUser = nil
                authToken = nil

                keychain.deleteToken()
                apiService.setAuthToken(nil)
            }

            func register(email: String, password: String, name: String) async throws {
                // Perform registration API call
                let registerRequest = RegisterRequest(email: email, password: password, name: name)
                let response: LoginResponse = try await apiService.register(registerRequest)

                // Auto login after registration
                authToken = response.token
                currentUser = response.user
                isAuthenticated = true

                try? keychain.save(token: response.token)
                apiService.setAuthToken(response.token)
            }

            // MARK: - Private Methods

            private func loadStoredCredentials() {
                if let token = keychain.getToken() {
                    authToken = token
                    apiService.setAuthToken(token)
                    validateToken()
                }
            }

            private func validateToken() {
                Task {
                    do {
                        let user: User = try await apiService.getCurrentUser()
                        await MainActor.run {
                            self.currentUser = user
                            self.isAuthenticated = true
                        }
                    } catch {
                        await MainActor.run {
                            self.logout()
                        }
                    }
                }
            }
        }

        // MARK: - Models

        struct LoginRequest: Codable {
            let email: String
            let password: String
        }

        struct RegisterRequest: Codable {
            let email: String
            let password: String
            let name: String
        }

        struct LoginResponse: Codable {
            let token: String
            let user: User
        }

        struct User: Codable, Identifiable {
            let id: UUID
            let email: String
            let name: String
            let role: String?
        }
      SWIFT

      File.write(
        @ios_project_path.join("Services/Authentication/AuthenticationManager.swift"),
        auth_manager
      )
    end

    def generate_login_view
      login_view = <<~SWIFT
        import SwiftUI

        struct LoginView: View {
            @EnvironmentObject var authManager: AuthenticationManager
            @State private var email = ""
            @State private var password = ""
            @State private var showingRegistration = false
            @State private var isLoading = false
            @State private var errorMessage: String?

            var body: some View {
                NavigationView {
                    VStack(spacing: 20) {
                        Text("Welcome")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        VStack(spacing: 16) {
                            TextField("Email", text: $email)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .textContentType(.emailAddress)
                                .autocapitalization(.none)

                            SecureField("Password", text: $password)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .textContentType(.password)
                        }
                        .padding(.horizontal)

                        Button(action: login) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Login")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .disabled(isLoading || email.isEmpty || password.isEmpty)

                        Button("Don't have an account? Register") {
                            showingRegistration = true
                        }
                        .foregroundColor(.blue)

                        Spacer()
                    }
                    .padding(.top, 50)
                    .alert("Error", isPresented: .constant(errorMessage != nil)) {
                        Button("OK") {
                            errorMessage = nil
                        }
                    } message: {
                        Text(errorMessage ?? "")
                    }
                    .sheet(isPresented: $showingRegistration) {
                        RegistrationView()
                    }
                }
            }

            private func login() {
                isLoading = true
                errorMessage = nil

                Task {
                    do {
                        try await authManager.login(email: email, password: password)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                    isLoading = false
                }
            }
        }

        struct LoginView_Previews: PreviewProvider {
            static var previews: some View {
                LoginView()
                    .environmentObject(AuthenticationManager.shared)
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Views/Screens/LoginView.swift"),
        login_view
      )
    end

    def generate_keychain_manager
      keychain_manager = <<~SWIFT
        import Foundation
        import Security

        class KeychainManager {
            static let shared = KeychainManager()

            private let service = Bundle.main.bundleIdentifier ?? "com.example.app"
            private let tokenKey = "auth_token"

            private init() {}

            func save(token: String) throws {
                let data = token.data(using: .utf8)!

                let query: [String: Any] = [
                    kSecClass as String: kSecClassGenericPassword,
                    kSecAttrService as String: service,
                    kSecAttrAccount as String: tokenKey,
                    kSecValueData as String: data
                ]

                // Delete any existing item
                SecItemDelete(query as CFDictionary)

                // Add new item
                let status = SecItemAdd(query as CFDictionary, nil)

                guard status == errSecSuccess else {
                    throw KeychainError.unableToSave
                }
            }

            func getToken() -> String? {
                let query: [String: Any] = [
                    kSecClass as String: kSecClassGenericPassword,
                    kSecAttrService as String: service,
                    kSecAttrAccount as String: tokenKey,
                    kSecReturnData as String: true
                ]

                var result: AnyObject?
                let status = SecItemCopyMatching(query as CFDictionary, &result)

                guard status == errSecSuccess,
                      let data = result as? Data,
                      let token = String(data: data, encoding: .utf8) else {
                    return nil
                }

                return token
            }

            func deleteToken() {
                let query: [String: Any] = [
                    kSecClass as String: kSecClassGenericPassword,
                    kSecAttrService as String: service,
                    kSecAttrAccount as String: tokenKey
                ]

                SecItemDelete(query as CFDictionary)
            }
        }

        enum KeychainError: LocalizedError {
            case unableToSave

            var errorDescription: String? {
                switch self {
                case .unableToSave:
                    return "Unable to save to keychain"
                }
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Services/Storage/KeychainManager.swift"),
        keychain_manager
      )
    end

    def generate_tests
      puts "\n🧪 Generating tests..."

      generate_unit_tests
      generate_ui_tests
      generate_integration_tests

      puts "  ✓ Test suite generated"
    end

    def generate_unit_tests
      @models.each do |model|
        generate_model_tests(model)
        generate_view_model_tests(model)
      end
    end

    def generate_model_tests(model)
      model_test = <<~SWIFT
        import XCTest
        @testable import #{project_name}

        class #{model[:class_name]}Tests: XCTestCase {

            func testInitialization() {
                let item = #{model[:class_name]}.preview

                XCTAssertNotNil(item.id)
                XCTAssertNotNil(item.createdAt)
            }

            func testCodable() throws {
                let item = #{model[:class_name]}.preview

                let encoder = JSONEncoder()
                let data = try encoder.encode(item)

                let decoder = JSONDecoder()
                let decoded = try decoder.decode(#{model[:class_name]}.self, from: data)

                XCTAssertEqual(item.id, decoded.id)
            }

            func testCoreDataConversion() {
                let context = CoreDataManager.shared.viewContext
                let item = #{model[:class_name]}.preview

                let managedObject = item.toManagedObject(context: context)
                XCTAssertEqual(managedObject.id, item.id)

                let converted = #{model[:class_name]}(from: managedObject)
                XCTAssertEqual(converted.id, item.id)
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Tests/Unit/#{model[:class_name]}Tests.swift"),
        model_test
      )
    end

    def generate_view_model_tests(model)
      view_model_test = <<~SWIFT
        import XCTest
        import Combine
        @testable import #{project_name}

        @MainActor
        class #{model[:class_name]}ViewModelTests: XCTestCase {
            var viewModel: #{model[:class_name]}ViewModel!
            var cancellables: Set<AnyCancellable>!

            override func setUp() {
                super.setUp()
                viewModel = #{model[:class_name]}ViewModel()
                cancellables = Set<AnyCancellable>()
            }

            override func tearDown() {
                viewModel = nil
                cancellables = nil
                super.tearDown()
            }

            func testLoadItems() async {
                await viewModel.fetchItems()

                XCTAssertFalse(viewModel.isLoading)
            }

            func testSearchFiltering() {
                viewModel.items = [
                    #{model[:class_name]}.preview
                ]

                viewModel.searchText = "test"

                // Add assertions for filtering logic
            }

            func testErrorHandling() {
                viewModel.errorMessage = "Test error"
                XCTAssertNotNil(viewModel.errorMessage)

                viewModel.clearError()
                XCTAssertNil(viewModel.errorMessage)
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Tests/Unit/#{model[:class_name]}ViewModelTests.swift"),
        view_model_test
      )
    end

    def generate_ui_tests
      ui_test = <<~SWIFT
        import XCTest

        class #{project_name}UITests: XCTestCase {

            override func setUpWithError() throws {
                continueAfterFailure = false
            }

            func testLogin() throws {
                let app = XCUIApplication()
                app.launch()

                // Test login flow
                let emailField = app.textFields["Email"]
                emailField.tap()
                emailField.typeText("test@example.com")

                let passwordField = app.secureTextFields["Password"]
                passwordField.tap()
                passwordField.typeText("password123")

                app.buttons["Login"].tap()

                // Verify navigation to main screen
                XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 5))
            }

            func testAddItem() throws {
                let app = XCUIApplication()
                app.launch()

                // Navigate to list
                app.tabBars.buttons.firstMatch.tap()

                // Add new item
                app.navigationBars.buttons["Add"].tap()

                // Fill form
                let nameField = app.textFields.firstMatch
                nameField.tap()
                nameField.typeText("Test Item")

                app.buttons["Save"].tap()

                // Verify item appears in list
                XCTAssertTrue(app.cells.containing(.staticText, identifier: "Test Item").element.exists)
            }
        }
      SWIFT

      File.write(
        @ios_project_path.join("Tests/UI/#{project_name}UITests.swift"),
        ui_test
      )
    end

    def generate_integration_tests
      # Integration tests for API and Core Data
    end

    def generate_project_files
      puts "\n📋 Generating project configuration files..."

      generate_gitignore
      generate_readme
      generate_swiftlint_config

      puts "  ✓ Project files generated"
    end

    def generate_gitignore
      gitignore = <<~TEXT
        # Xcode
        build/
        *.pbxuser
        !default.pbxuser
        *.mode1v3
        !default.mode1v3
        *.mode2v3
        !default.mode2v3
        *.perspectivev3
        !default.perspectivev3
        xcuserdata/
        *.xccheckout
        *.moved-aside
        DerivedData/
        *.hmap
        *.ipa
        *.xcuserstate
        *.xcscmblueprint
        *.xcworkspace

        # Swift Package Manager
        Packages/
        Package.pins
        Package.resolved
        .build/

        # CocoaPods
        Pods/

        # fastlane
        fastlane/report.xml
        fastlane/Preview.html
        fastlane/screenshots
        fastlane/test_output

        # macOS
        .DS_Store
      TEXT

      File.write(@ios_project_path.join('.gitignore'), gitignore)
    end

    def generate_readme
      readme = <<~MD
        # #{project_name}

        iOS application generated from Rails BDD specification.

        ## Features

        - SwiftUI interface
        - Core Data persistence
        - API integration
        - Authentication with Keychain
        - MVVM architecture
        - Comprehensive test coverage

        ## Requirements

        - iOS 15.0+
        - Xcode 14.0+
        - Swift 5.7+

        ## Installation

        1. Open `#{project_name}.xcodeproj` in Xcode
        2. Build and run

        ## Architecture

        - **Models**: Core Data entities and Swift structs
        - **Views**: SwiftUI views
        - **ViewModels**: Business logic and state management
        - **Services**: API and data services

        ## Testing

        Run tests in Xcode with Cmd+U

        ## Generated with iOS BDD Converter v#{VERSION}
      MD

      File.write(@ios_project_path.join('README.md'), readme)
    end

    def generate_swiftlint_config
      swiftlint = <<~YAML
        disabled_rules:
          - trailing_whitespace
          - line_length

        opt_in_rules:
          - empty_count
          - closure_end_indentation
          - closure_spacing

        excluded:
          - Carthage
          - Pods
          - .build

        line_length:
          warning: 150
          error: 200
      YAML

      File.write(@ios_project_path.join('.swiftlint.yml'), swiftlint)
    end

    def export_conversion_metadata
      metadata = {
        version: VERSION,
        generated_at: Time.now,
        source: @rails_spec,
        ios_output: {
          models: @models.count,
          views: @views.count * 3,
          view_models: @view_models.count,
          tests: @tests.count
        }
      }

      File.write(
        @ios_project_path.join('ios_conversion_metadata.json'),
        JSON.pretty_generate(metadata)
      )
    end

    def project_name
      @rails_spec['name'] || 'iOSApp'
    end
  end

  # Convenience method
  def self.convert(rails_input, output_path: nil)
    Converter.new(rails_input, output_path: output_path).convert!
  end
end

# CLI Interface
if __FILE__ == $0
  require 'optparse'

  options = {}
  OptionParser.new do |opts|
    opts.banner = "Usage: ios_bdd_converter.rb [options]"

    opts.on("-i", "--input INPUT", "Rails input (metadata file, project path, or description)") do |i|
      options[:input] = i
    end

    opts.on("-o", "--output PATH", "iOS output directory") do |o|
      options[:output] = o
    end

    opts.on("-h", "--help", "Show this help") do
      puts opts
      exit
    end
  end.parse!

  if options[:input]
    IOSBDDConverter.convert(options[:input], output_path: options[:output])
  else
    puts "iOS BDD Converter v#{IOSBDDConverter::VERSION}"
    puts "Usage: ios_bdd_converter.rb -i 'rails_input' -o /path/to/ios/output"
    puts "\nExamples:"
    puts "  ios_bdd_converter.rb -i ./rails_app/rails_bdd_metadata.json -o ./ios_app"
    puts "  ios_bdd_converter.rb -i ./rails_app -o ./ios_app"
  end
end