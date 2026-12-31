import SwiftUI
#if os(iOS)
import Foundation
#endif

@main
struct NestPGApp: App {
    var body: some Scene { WindowGroup { Home() } }
}

struct Room: Identifiable, Codable {
    let id: Int
    let rent: String
    var beds: [String]
    var floor: Int { id / 100 }
    var vacant: Int { beds.filter { $0.isEmpty }.count }

    init(_ id: Int, _ rent: String, _ beds: [String]) {
        self.id = id
        self.rent = rent
        self.beds = beds
    }

    static let sample = [
        Room(101, "8,500", ["Arjun", "", "Kiran"]),
        Room(102, "7,000", ["Rahul", "Sanjay", "", ""]),
        Room(103, "11,000", ["Vivek", "Rohan"]),
        Room(104, "8,500", ["", "Naveen", "Manoj"]),
        Room(201, "11,000", ["Anil", ""]),
        Room(202, "8,500", ["Siddharth", "Ajay", "Ravi"]),
        Room(203, "7,000", ["", "Ganesh", "Suresh", ""]),
        Room(204, "8,500", ["Varun", "", "Nikhil"]),
        Room(301, "7,000", ["", "Pranav", "Teja", "Raj"]),
        Room(302, "11,000", ["", ""]),
        Room(303, "8,500", ["Sai", "Akhil", ""]),
        Room(304, "8,500", ["Krishna", "Hari", "Vinay"])
    ]
    static func load() -> [Room] {
        #if os(iOS)
        if let data = UserDefaults.standard.data(forKey: "rooms.v1"),
           let saved = try? JSONDecoder().decode([Room].self, from: data) { return saved }
        #endif
        return sample
    }
    static func save(_ rooms: [Room]) {
        #if os(iOS)
        UserDefaults.standard.set(try? JSONEncoder().encode(rooms), forKey: "rooms.v1")
        #endif
    }
}

let ink = Color(red: 0.09, green: 0.11, blue: 0.21)
let muted = Color(red: 0.36, green: 0.4, blue: 0.49)
let accent = Color(red: 0.30, green: 0.28, blue: 0.86)
let paper = Color(red: 0.957, green: 0.962, blue: 0.983)
let green = Color(red: 0.01, green: 0.48, blue: 0.35)
let mint = Color(red: 0.90, green: 0.985, blue: 0.95)
let floors = ["Ground", "1st", "2nd", "3rd"]

struct Home: View {
    @State private var rooms = Room.load()
    @State private var floor = 1
    @State private var sharing = 0
    @State private var availableOnly = false
    @State private var searching = false
    @State private var query = ""
    @State private var panel = ""
    @State private var selected = 0
    @State private var bed = 0
    @State private var name = ""
    @State private var confirming = false

    var capacity: Int { rooms.reduce(0) { $0 + $1.beds.count } }
    var vacant: Int { rooms.reduce(0) { $0 + $1.vacant } }
    var matching: [Int] {
        rooms.indices.filter { index in
            let r = rooms[index]
            return (sharing == 0 || r.beds.count == sharing)
                && (!availableOnly || r.vacant > 0)
                && (query.isEmpty || String(r.id).contains(query)
                    || r.beds.contains { $0.lowercased().contains(query.lowercased()) })
        }
    }

    var shownFloor: Int {
        if !query.isEmpty, !matching.contains(where: { rooms[$0].floor == floor }),
           let first = matching.first { return rooms[first].floor }
        return floor
    }
    var visible: [Int] { matching.filter { rooms[$0].floor == shownFloor } }

    var body: some View {
        ZStack(alignment: .bottom) {
            paper.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 16) {
                        if !searching { summary }
                        controls
                        if visible.isEmpty {
                            Text("No rooms match").font(.headline).padding(.top, 30)
                            Button("Clear search and filters") {
                                resetFilters()
                                searching = false
                                query = ""
                            }.foregroundColor(accent)
                        }
                        section()
                    }.padding(.horizontal, 16).padding(.bottom, 30)
                }
            }
            .accessibilityHidden(!panel.isEmpty)
            #if !os(iOS)
            if !panel.isEmpty {
                Color.black.opacity(0.35).ignoresSafeArea().onTapGesture { close() }
                editor
            }
            #endif
        }
        .foregroundColor(ink)
        .buttonStyle(.plain)
        #if os(iOS)
        .preferredColorScheme(.light)
        .sheet(isPresented: Binding(get: { !panel.isEmpty }, set: { if !$0 { close() } })) {
            editor.presentationDetents([.height(315), .large]).presentationDragIndicator(.visible)
        }
        #endif
    }

    var header: some View {
        HStack(spacing: 10) {
            if searching {
                TextField("Room number or tenant", text: $query)
                    .padding(12).background(Color.white).cornerRadius(12)
                Button("Cancel") { searching = false; query = "" }.foregroundColor(accent)
            } else {
                Glyph(kind: "building").foregroundColor(.white)
                    .frame(width: 23, height: 23).frame(width: 36, height: 36)
                    .background(accent).cornerRadius(11)
                Text("Maple Residency").font(.system(size: 21, weight: .bold))
                Spacer()
                Button { searching = true } label: {
                    Glyph(kind: "search").frame(width: 23, height: 23).frame(width: 44, height: 44)
                        .background(Color.white).clipShape(Circle())
                }.accessibilityLabel("Find room or tenant")
            }
        }.padding(.horizontal, 16).padding(.vertical, 12)
    }

    var summary: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text("\(vacant)").font(.system(size: 36, weight: .bold))
                    Text(vacant == 1 ? "vacant bed" : "vacant beds").font(.system(size: 17, weight: .semibold))
                }
                Text("\(capacity - vacant) of \(capacity) beds occupied").font(.system(size: 14)).opacity(0.9)
            }.foregroundColor(.white).padding(.leading, 18)
            Spacer(minLength: 0)
        }
        .frame(height: 108)
        .background(GeometryReader { proxy in
            Skyline().offset(x: max(0, 350 - proxy.size.width))
        })
        .background(LinearGradient(colors: [accent, Color(red: 0.44, green: 0.43, blue: 0.99)], startPoint: .leading, endPoint: .trailing))
        .cornerRadius(20)
    }

    var controls: some View {
        HStack(spacing: 7) {
            ForEach(1..<4, id: \.self) { f in
                Button { floor = f } label: {
                    Text(floors[f] + " Floor").font(.system(size: 14, weight: .semibold))
                        .foregroundColor(shownFloor == f ? .white : muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(shownFloor == f ? accent : Color.white).cornerRadius(13)
                }
            }
            Button { panel = "Filters" } label: {
                Glyph(kind: "filters").frame(width: 21, height: 21).frame(width: 44, height: 44)
                    .foregroundColor(sharing != 0 || availableOnly ? .white : ink)
                    .background(sharing != 0 || availableOnly ? accent : Color.white).cornerRadius(13)
            }.accessibilityLabel("Filter rooms")
        }
    }

    func section() -> some View {
        let indices = visible
        let count = indices.reduce(0) { $0 + rooms[$1].vacant }
        return VStack(spacing: 12) {
            if !indices.isEmpty {
                HStack {
                    Text(indices.count == 1 ? "1 room" : "\(indices.count) rooms").font(.system(size: 20, weight: .bold))
                    Spacer()
                    Text(count == 1 ? "1 vacant bed" : "\(count) vacant beds").font(.system(size: 14, weight: .medium)).foregroundColor(muted)
                }.padding(.horizontal, 2)
                ForEach(indices, id: \.self) { index in
                    card(index)
                }
            }
        }
    }

    func card(_ index: Int) -> some View {
        let r = rooms[index]
        return VStack(spacing: 13) {
            HStack(spacing: 7) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Room \(r.id)").font(.system(size: 18, weight: .bold))
                    HStack(spacing: 6) {
                        Text("\(r.beds.count) sharing").foregroundColor(muted)
                        Circle().fill(muted.opacity(0.55)).frame(width: 3, height: 3)
                        Text(r.vacant == 0 ? "Full" : "\(r.vacant) vacant")
                            .foregroundColor(r.vacant == 0 ? muted : green).fontWeight(.medium)
                    }.font(.system(size: 14))
                }
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("₹\(r.rent)").font(.system(size: 17, weight: .semibold))
                    Text("/mo").font(.system(size: 13)).foregroundColor(muted)
                }
            }
            HStack(spacing: 8) {
                ForEach(r.beds.indices, id: \.self) { slot in
                    tile(index, slot)
                }
            }
        }.padding(15).background(Color.white).cornerRadius(18)
    }

    func tile(_ index: Int, _ slot: Int) -> some View {
        let tenant = rooms[index].beds[slot]
        let free = tenant.isEmpty
        return Button {
            selected = index
            bed = slot
            name = tenant
            panel = free ? "Add tenant" : "Tenant details"
        } label: {
            VStack(spacing: 5) {
                Glyph(kind: free ? "plus" : "bed").frame(width: 24, height: 22)
                Text(free ? "Vacant" : String(tenant.prefix { !$0.isWhitespace }))
                    .font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundColor(free ? green : muted)
            .frame(maxWidth: .infinity, minHeight: 68)
            .background(free ? mint : paper).cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(free ? green.opacity(0.65) : Color.clear, style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
        }.accessibilityLabel("Room \(rooms[index].id), bed \(slot + 1), \(free ? "vacant, add tenant" : tenant)")
    }

    func close() { panel = ""; confirming = false; name = "" }
    func resetFilters() { availableOnly = false; sharing = 0 }
    var cleanName: String { name.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ") }
    func assign(_ value: String) {
        rooms[selected].beds[bed] = value
        Room.save(rooms)
        close()
    }

    var editor: some View {
        let room = rooms[selected]
        return VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text(panel).font(.system(size: 23, weight: .bold))
                Spacer()
                Button(panel == "Filters" ? "Reset" : "Cancel") { if panel == "Filters" { resetFilters() } else { close() } }.foregroundColor(accent).frame(height: 44)
            }
            if panel == "Filters" {
                Text("Sharing type").font(.headline)
                HStack {
                    ForEach([0, 2, 3, 4], id: \.self) { n in
                        Button { sharing = n } label: {
                            Text(n == 0 ? "Any" : "\(n)").frame(maxWidth: .infinity, minHeight: 44)
                                .foregroundColor(sharing == n ? .white : ink)
                                .background(sharing == n ? accent : paper).cornerRadius(12)
                        }
                    }
                }
                Toggle("Only rooms with vacancies", isOn: $availableOnly)
                primary("Done", accent) { close() }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Room \(room.id)  •  Bed \(bed + 1)").font(.headline)
                    Text("\(floors[room.floor]) Floor  •  \(room.beds.count) sharing  •  ₹\(room.rent)/mo").foregroundColor(muted).font(.subheadline)
                }
                if panel == "Add tenant" {
                    TenantInput(name: $name) { if !cleanName.isEmpty { assign(cleanName) } }
                    primary("Add tenant", cleanName.isEmpty ? muted : accent) { assign(cleanName) }
                        .disabled(cleanName.isEmpty)
                } else {
                    Text(name).font(.title2).bold()
                    primary(confirming ? "Confirm check-out" : "Check out", .red) {
                        if confirming { assign("") } else { confirming = true }
                    }
                }
            }
        }.padding(20).padding(.bottom, 14).background(Color.white).cornerRadius(22)
        .foregroundColor(ink).buttonStyle(.plain)
    }

    func primary(_ title: String, _ color: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.headline).foregroundColor(.white).frame(maxWidth: .infinity, minHeight: 52)
                .background(color).cornerRadius(14)
        }
    }
}

struct TenantInput: View {
    @Binding var name: String
    let save: () -> Void
    #if os(iOS)
    @FocusState private var focused: Bool
    #endif
    var body: some View {
        TextField("Tenant name", text: $name)
            #if os(iOS)
            .textContentType(.name).textInputAutocapitalization(.words)
            .focused($focused).onAppear { focused = true }
            .submitLabel(.done).onSubmit(save)
            #endif
            .padding(15).background(paper).cornerRadius(12)
    }
}
