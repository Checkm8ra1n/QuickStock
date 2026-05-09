//
//  ContentView.swift
//  QuickStock
//
//  Created by Checkm8ra1n on 08/05/26.
//

import SwiftUI

// MARK: - CATEGORY

enum Category: String, CaseIterable, Identifiable {
    case juices
    case drinks
    case aperitifs
    case waters
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .juices:
            return String(localized: "category.juices")
        case .drinks:
            return String(localized: "category.drinks")
        case .aperitifs:
            return String(localized: "category.aperitifs")
        case .waters:
            return String(localized: "category.waters")
        }
    }
}

// MARK: - PRODUCT

struct Product: Identifiable {
    let id = UUID()
    var name: String
    var category: Category
}

// MARK: - VIEW

struct ContentView: View {
    
    @State private var products: [Product] = [
        
        Product(name: "ACE", category: .juices),
        Product(name: "Pear", category: .juices),
        Product(name: "Peach", category: .juices),
        Product(name: "Pineapple", category: .juices),
        Product(name: "Apricot", category: .juices),
        Product(name: "Orange", category: .juices),
        Product(name: "Blueberry", category: .juices),
        
        Product(name: "Coca Cola", category: .drinks),
        Product(name: "Coca Cola Zero", category: .drinks),
        Product(name: "Fanta", category: .drinks),
        Product(name: "Tea Lemon", category: .drinks),
        Product(name: "Tea Peach", category: .drinks),
        Product(name: "Sprite", category: .drinks),
        Product(name: "Chinotto", category: .drinks),
        
        Product(name: "Gingerino", category: .aperitifs),
        Product(name: "Crodino", category: .aperitifs),
        Product(name: "Campari Soda", category: .aperitifs),
        Product(name: "Tonic Water", category: .aperitifs),
        
        Product(name: "Still Water (0.50)", category: .waters),
        Product(name: "Sparkling Water (0.50)", category: .waters),
        Product(name: "Still Water (0.75)", category: .waters),
        Product(name: "Sparkling Water (0.75)", category: .waters),
        Product(name: "Still Bottle Water", category: .waters),
        Product(name: "Sparkling Bottle Water", category: .waters)
    ]
    
    @State private var counts: [UUID: Int] = [:]
    
    // ADD
    @State private var showAdd = false
    @State private var newName = ""
    @State private var newCategory: Category = .juices
    
    // REPORT
    @State private var showReport = false
    
    var body: some View {
        NavigationStack {
            List {
                
                ForEach(Category.allCases) { category in
                    
                    Section(category.title) {
                        
                        ForEach(products.filter { $0.category == category }) { product in
                            
                            row(product)
                        }
                        .onDelete { indexSet in
                            
                            let items = products.filter { $0.category == category }
                            
                            for index in indexSet {
                                let id = items[index].id
                                products.removeAll { $0.id == id }
                                counts[id] = nil
                            }
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "app.title"))
            
            // TOOLBAR
            .toolbar {
                
                Button {
                    resetAll()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            
            // ADD
            .sheet(isPresented: $showAdd) {
                addSheet
            }
            
            // REPORT
            .sheet(isPresented: $showReport) {
                reportSheet
            }
            
            // FLOATING REPORT BUTTON
            .overlay(alignment: .bottom) {
                Button {
                    showReport = true
                } label: {
                    Text(String(localized: "report.title"))
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding()
                        .shadow(radius: 5)
                }
            }
        }
    }
    
    // MARK: - ROW (CLEANED)
    
    func row(_ product: Product) -> some View {
        HStack {
            
            Text(product.name)
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("\(counts[product.id, default: 0])")
                .bold()
                .frame(width: 40)
        }
        .contentShape(Rectangle())
        
        // +1
        .onTapGesture {
            counts[product.id, default: 0] += 1
        }
        
        // -1
        .onLongPressGesture(minimumDuration: 0.4) {
            let current = counts[product.id, default: 0]
            if current > 0 {
                counts[product.id] = current - 1
            }
        }
    }
    
    // MARK: - RESET
    
    func resetAll() {
        for key in counts.keys {
            counts[key] = 0
        }
    }
    
    // MARK: - ADD SHEET
    
    var addSheet: some View {
        NavigationStack {
            Form {
                
                TextField(String(localized: "add.product_name"), text: $newName)
                
                Picker(String(localized: "add.category"), selection: $newCategory) {
                    ForEach(Category.allCases) { cat in
                        Text(cat.title)
                            .tag(cat)
                    }
                }
                
                Button(String(localized: "action.add")) {
                    products.append(Product(name: newName, category: newCategory))
                    newName = ""
                    showAdd = false
                }
                .disabled(newName.isEmpty)
            }
            .navigationTitle(String(localized: "add.title"))
        }
    }
    
    // MARK: - REPORT
    
    var reportSheet: some View {
        NavigationStack {
            List {
                
                let filtered = products.filter { (counts[$0.id, default: 0]) > 0 }
                
                if filtered.isEmpty {
                    Text(String(localized: "report.empty"))
                } else {
                    
                    ForEach(filtered) { product in
                        HStack {
                            Text(product.name)
                            Spacer()
                            Text("\(counts[product.id, default: 0])")
                                .bold()
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "report.title"))
        }
    }
}
#Preview {
    ContentView()
}
