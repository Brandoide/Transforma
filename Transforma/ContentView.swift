import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var manager = ConversionManager()
    @State private var isTargeted = false
    @State private var selectedFormat: Format = .png
    @State private var selection = Set<UUID>()
    
    // Duplicate checking
    @State private var duplicateFilesToConfirm: [URL] = []
    @State private var showingDuplicateAlert = false
    
    private var hasCompletedTasks: Bool {
        manager.tasks.contains { if case .completed = $0.state { return true }; return false }
    }
    
    private var hasPendingTasks: Bool {
        manager.tasks.contains { $0.state == .pending }
    }
    
    var body: some View {
        HStack(spacing: 0) {
            SidebarView(selectedFormat: $selectedFormat)
                .onChange(of: selectedFormat) { newFormat in
                    manager.updatePendingTasksFormat(to: newFormat)
                }
                .frame(width: 240)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                .padding(.leading, 16)
                .padding(.top, 45)
                .padding(.bottom, 16)
                
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    // Top Header -> Apple Music Style
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Transforma")
                                .font(.system(size: 38, weight: .heavy, design: .rounded))
                                .tracking(-0.5)
                            
                            Text("Conversión a \(selectedFormat.rawValue.uppercased())")
                                .font(.title3)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        
                        // Botones de acción superior (Glass Buttons)
                        HStack(spacing: 12) {
                            if !selection.isEmpty {
                                Button(action: {
                                    for id in selection { manager.removeTask(id: id) }
                                    selection.removeAll()
                                }) {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.15), lineWidth: 1))
                                .focusable(false)
                                .help("Eliminar seleccionados")
                            }
                            
                            Button(action: selectFilesToLoad) {
                                Label("Añadir", systemImage: "plus")
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.15), lineWidth: 1))
                            .focusable(false)
                            .help("Añadir archivos")
                            
                            Button(action: { manager.clearCompleted() }) {
                                Image(systemName: "clear")
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.15), lineWidth: 1))
                            .focusable(false)
                            .help("Limpiar completados")
                            .disabled(!hasCompletedTasks)
                            .opacity(!hasCompletedTasks ? 0.5 : 1)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 35)
                    .padding(.bottom, 10)
                    
                    // Contenido Principal
                    if manager.tasks.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "arrow.down.doc.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                                .foregroundColor(.primary.opacity(0.6))
                            
                            Button(action: selectFilesToLoad) {
                                Text("Cargar archivos")
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)
                            .background(.thickMaterial, in: Capsule())
                            .focusable(false)
                            
                            Text("O arrástralos aquí")
                                .font(.title3)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.bottom, 100)
                    } else {
                        List(selection: $selection) {
                            ForEach(manager.tasks) { task in
                                TaskRowView(task: task)
                                    .tag(task.id)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            manager.removeTask(id: task.id)
                                        } label: {
                                            Text("Eliminar")
                                            Image(systemName: "trash")
                                        }
                                    }
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .onDeleteCommand {
                             for id in selection { manager.removeTask(id: id) }
                             selection.removeAll()
                        }
                        .safeAreaInset(edge: .bottom) {
                            Color.clear.frame(height: 120)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                
                // Floating Bottom Control Bar
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(manager.customOutputDirectory == nil ? "Destino: Carpeta Original" : "Destino: \(manager.customOutputDirectory!.lastPathComponent)")
                            .font(.headline)
                        Text(manager.customOutputDirectory == nil ? "El archivo se guardará en la misma ubicación que el original" : "Carpeta principal personalizada")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Button(action: selectOutputFolder) {
                        Text("Cambiar")
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
                    .focusable(false)
                    
                    Spacer()
                    
                    Button {
                        manager.processPendingTasks()
                    } label: {
                        Text("Transformar")
                            .font(.headline)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    // Uso de Material en lugar de Accent Color
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
                    .focusable(false)
                    .disabled(!hasPendingTasks)
                    .opacity(!hasPendingTasks ? 0.4 : 1)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.white.opacity(0.15), lineWidth: 1))
                .shadow(color: .black.opacity(0.12), radius: 30, x: 0, y: 15)
                .padding(.horizontal, 30)
                .padding(.bottom, 30)
            }


            .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
                handleDrop(providers: providers)
            }
            .overlay(
                Group {
                    if isTargeted {
                        ZStack {
                            Color.primary.opacity(0.1)
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.primary.opacity(0.5), style: StrokeStyle(lineWidth: 4, dash: [10]))
                                .padding(20)
                            Text("Suelta para añadir")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                        }
                        .ignoresSafeArea()
                    }
                }
            )
        }
        .liquidGlassBackground()
        .ignoresSafeArea(.all, edges: .top)
        .frame(minWidth: 800, minHeight: 500)
        .alert("Archivo ya cargado", isPresented: $showingDuplicateAlert) {
            Button("Agregar clon") {
                manager.addFiles(duplicateFilesToConfirm, targetFormat: selectedFormat)
                duplicateFilesToConfirm.removeAll()
            }
            Button("Descartar", role: .cancel) {
                duplicateFilesToConfirm.removeAll()
            }
        } message: {
            Text("Uno o más archivos seleccionados ya existen en tu lista de tareas. ¿Estás seguro de que deseas agregarlos de nuevo para convertirlos?")
        }
    }
    
    private func handleAddFiles(_ urls: [URL]) {
        var newUrls = [URL]()
        var duplicates = [URL]()
        
        for url in urls {
            if manager.tasks.contains(where: { $0.sourceURL == url }) {
                duplicates.append(url)
            } else {
                newUrls.append(url)
            }
        }
        
        if !newUrls.isEmpty {
            manager.addFiles(newUrls, targetFormat: selectedFormat)
        }
        
        if !duplicates.isEmpty {
            duplicateFilesToConfirm = duplicates
            showingDuplicateAlert = true
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        var result = false
        var loadedCount = 0
        var totalLoadedUrls = [URL]()
        
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                _ = provider.loadObject(ofClass: URL.self) { url, error in
                    if let url = url {
                        DispatchQueue.main.async {
                            totalLoadedUrls.append(url)
                            loadedCount += 1
                            if loadedCount == providers.count {
                                handleAddFiles(totalLoadedUrls)
                            }
                        }
                    } else {
                        DispatchQueue.main.async {
                            loadedCount += 1
                            if loadedCount == providers.count && !totalLoadedUrls.isEmpty {
                                handleAddFiles(totalLoadedUrls)
                            }
                        }
                    }
                }
                result = true
            } else {
                loadedCount += 1
            }
        }
        return result
    }
    
    private func selectFilesToLoad() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.message = "Selecciona los archivos que deseas convertir."
        panel.prompt = "Cargar"
        
        if panel.runModal() == .OK {
            handleAddFiles(panel.urls)
        }
    }
    
    private func selectOutputFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Selecciona la carpeta donde se guardarán los archivos convertidos."
        panel.prompt = "Seleccionar"
        
        if panel.runModal() == .OK, let url = panel.url {
            _ = url.startAccessingSecurityScopedResource()
            manager.customOutputDirectory = url
        }
    }
}

struct SidebarView: View {
    @Binding var selectedFormat: Format
    
    var body: some View {
        List(selection: Binding(
            get: { selectedFormat },
            set: { if let newValue = $0 { selectedFormat = newValue } }
        )) {
            ForEach(FormatCategory.allCases) { category in
                Section(header: Text(category.rawValue)) {
                    ForEach(category.formats) { format in
                        Text(format.rawValue.uppercased())
                            .tag(format)
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
    }
}

#Preview {
    ContentView()
}
