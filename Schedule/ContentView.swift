import SwiftUI
import WebKit

struct ContentView: View {
    @State var dayOneIsActivate:Bool = true
    @State var dayTwoIsActivate:Bool = false
    @State var regularIsActivate:Bool = true
    @State var pltIsActivate:Bool = false
    @State var collabIsActivate:Bool = false
    @State var block:String = "Block A\nBlock B\nBlock C\nBlock D"
    @State var block_content:String = ""
    @State var time:String = "8:30 - 9:50\n10:00 - 11:20\n11:30 - 12:50\n12:50 - 13:35\n13:40 - 15:00"
    @State var content:String = "Block A/E\nBlock B/F\nBlock C/G\nLunch\nBlock D/H"
    @State private var showWebPage = false
    @State private var todaySchedule: String = ""
    @State private var schoolSessionToday = true
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("blockA") var blockA:String = ""
    @AppStorage("blockB") var blockB:String = ""
    @AppStorage("blockC") var blockC:String = ""
    @AppStorage("blockD") var blockD:String = ""
    @AppStorage("blockE") var blockE:String = ""
    @AppStorage("blockF") var blockF:String = ""
    @AppStorage("blockG") var blockG:String = ""
    @AppStorage("blockH") var blockH:String = ""
    @State var daynumber:String = ""
    @State private var showScheduleSetup: Bool = false
    var navigationTitleVar: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good Morning"
        case 12..<18:
            return "Good Afternoon"
        default:
            return "Good Evening"
        }
    }
    init() {
        let hour = Calendar.current.component(.hour, from: Date())
        if (15..<24).contains(hour) {
            _schoolSessionToday = State(initialValue: false)
        } else {
            _schoolSessionToday = State(initialValue: true)
        }
    }
    var body: some View {
        TabView {
            NavigationStack {
                Spacer()
                ScrollView {
                    VStack(spacing: 10) {
                        Text(navigationTitleVar)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .font(.largeTitle)
                            .padding(.top, 47.5)
                            .padding(.leading)
                            .padding(.bottom, 14)
                            .font(.title)
                            .fontWeight(.bold)
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .frame(height: 90)
                                .foregroundColor(.black)
                                .shadow(color: .gray, radius: 2)
                            VStack(alignment: .leading) {
                                Text(todaySchedule.isEmpty ? "" : schoolSessionToday ? "Today is" : "Tomorrow is")
                                    .font(.headline)
                                    .padding([.top, .leading])
                                Text("\(daynumber)\(todaySchedule.isEmpty ? "No Class in Session" : todaySchedule)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .padding(.leading)
                            }
                            .foregroundStyle(.white)
                            .onAppear {
                                let formatter = DateFormatter()
                                formatter.dateFormat = "yyyy-MM-dd"
                                let targetDate: Date
                                if schoolSessionToday == false {
                                    targetDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
                                } else {
                                    targetDate = Date()
                                }
                                let formattedDay = formatter.string(from: targetDate)
                                todaySchedule = loadSchedule(for: formattedDay)

                                if todaySchedule.contains("PLT") {
                                    plt()
                                } else if todaySchedule.contains("COLLAB") {
                                    collab()
                                } else {
                                    regular()
                                }
                                if todaySchedule.contains("D") {
                                    dayOne()
                                    daynumber = "Day 1 - "
                                } else if todaySchedule.contains("E") {
                                    dayTwo()
                                    daynumber = "Day 2 - "
                                } else {
                                    dayOne()
                                }
                            }
                        }
                        .padding([.leading, .trailing])
                        .padding(.bottom, 20)
                        Text("Student Schedule")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding([.top, .leading])
                        .font(.title)
                        .fontWeight(.bold)
                        HStack {
                            Button(action: {
                                dayOne()
                            }) {
                                Text("Day 1")
                                    .font(.headline)
                                    .foregroundColor(dayOneIsActivate ? Color.white : (colorScheme == .dark ? Color.white : Color.black))
                                    .padding(.vertical, 7.5)
                                    .frame(maxWidth: .infinity)
                                    .background(dayOneIsActivate ? Color.blue : (colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)))
                                    .cornerRadius(12)
                            }
                            Button(action: {
                                dayTwo()
                            }) {
                                Text("Day 2")
                                    .font(.headline)
                                    .foregroundColor(dayTwoIsActivate ? Color.white : (colorScheme == .dark ? Color.white : Color.black))
                                    .padding(.vertical, 7.5)
                                    .frame(maxWidth: .infinity)
                                    .background(dayTwoIsActivate ? Color.blue : (colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .frame(height: 140)
                                .foregroundColor(Color(red: 160/255, green: 212/255, blue: 144/255))
                                .shadow(color: .gray, radius: 2)
                            HStack {
                                if blockA.isEmpty {
                                    Text("Setup a new schedule")
                                        .font(.title)
                                        .padding(.top, 20)
                                        .foregroundStyle(.white)
                                        .fontWeight(.semibold)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                } else {
                                    VStack(alignment: .leading) {
                                        let blockLines = block.components(separatedBy: "\n")
                                        let contentLines = block_content.components(separatedBy: "\n")
                                        ForEach(Array(blockLines.enumerated()), id: \.offset) { index, blockName in
                                            HStack {
                                                Text(blockName)
                                                    .font(.title2)
                                                    .foregroundStyle(.white)
                                                    .fontWeight(.semibold)
                                                    .frame(width: 100, alignment: .leading)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                if index < contentLines.count {
                                                    Text(contentLines[index])
                                                        .font(.title2)
                                                        .foregroundStyle(.white)
                                                        .fontWeight(.semibold)
                                                        .lineLimit(1)
                                                        .truncationMode(.tail)
                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.top)
                                }
                                Button(action: {
                                    showScheduleSetup = true
                                }) {
                                    Image(systemName: "pencil")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                    .padding([.top, .trailing])
                                    .padding(.bottom, 85)
                                }
                            }
                        }
                        .padding([.leading, .trailing])
                        .padding(.bottom, 20)
                        Text("Bell Scedule")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding([.top, .leading])
                        .font(.title)
                        .fontWeight(.bold)
                        HStack {
                            Button(action: {
                                regular()
                            }) {
                                Text("Regular Day")
                                .font(.headline)
                                .foregroundColor(regularIsActivate ? Color.white : (colorScheme == .dark ? Color.white : Color.black))
                                .padding(.vertical, 7.5)
                                .frame(maxWidth: .infinity)
                                .background(regularIsActivate ? Color.blue : (colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)))
                                .cornerRadius(12)
                            }
                            Button(action: {
                                plt()
                            }) {
                                Text("PLT Day")
                                .font(.headline)
                                .foregroundColor(pltIsActivate ? Color.white : (colorScheme == .dark ? Color.white : Color.black))
                                .padding(.vertical, 7.5)
                                .frame(maxWidth: .infinity)
                                .background(pltIsActivate ? Color.blue : (colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)))
                                .cornerRadius(12)
                            }
                            Button(action: {
                                collab()
                            }) {
                                Text("Collab Day")
                                .font(.headline)
                                .foregroundColor(collabIsActivate ? Color.white : (colorScheme == .dark ? Color.white : Color.black))
                                .padding(.vertical, 7.5)
                                .frame(maxWidth: .infinity)
                                .background(collabIsActivate ? Color.blue : (colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .frame(height: regularIsActivate ? 175 : 205)
                                .foregroundColor(Color(red: 128/255, green: 0.0, blue: 0.0))
                                .shadow(color: .gray, radius: 2)
                            HStack {
                                Text(time)
                                .font(.title2)
                                .foregroundStyle(.white)
                                .fontWeight(.semibold)
                                .padding([.top, .leading], 20)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Text(content)
                                .font(.title2)
                                .foregroundStyle(.white)
                                .fontWeight(.semibold)
                                .padding([.top, .trailing], 20)
                            }	
                        }
                        .padding([.leading, .trailing])
                        .padding(.bottom, 20)
                        VStack {
                            Text("School Calendar")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .font(.title)
                            .fontWeight(.bold)
                            .padding(.bottom, 5)
                            HStack {
                                Text("View Calendar")
                                Spacer()
                                Image(systemName: "arrow.right")
                                .foregroundColor(.primary)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 12.5)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255))
                            .cornerRadius(12)
                            .onTapGesture {
                                showWebPage = true
                            }
                        }
                        .padding()
                    }
                    .navigationDestination(isPresented: $showWebPage) {
                        WebView(url: URL(string: "https://rhs.sd38.bc.ca/files/rhs/2025/07/RSS%20Calendar%202025-2026.pdf")!)
                        .navigationTitle("Calendar")
                        .navigationBarTitleDisplayMode(.inline)
                    }
                Text("alpha build 0.1022.2313")
                Spacer()
                }
            }
            .sheet(isPresented: $showScheduleSetup) {
                ScheduleSetupView()
            }
            .onChange(of: showScheduleSetup) {
                if !showScheduleSetup {
                    if dayTwoIsActivate {
                        dayTwo()
                    } else {
                        dayOne()
                    }
                }
            }
            .tabItem {
                Label("Schedule", systemImage: "calendar.badge.clock")
            }
            NavigationStack {
                PLTView()
            }
            .tabItem {
                Label("PLT", systemImage: "graduationcap.fill")
            }
            NavigationStack {
                LockerView()
            }
            .tabItem {
                Label("Locker", systemImage: "lock")
            }
        }
    }
    func dayOne() {
        dayOneIsActivate = true
        dayTwoIsActivate = false
        block = "Block A\nBlock B\nBlock C\nBlock D"
        block_content = "\(blockA)\n\(blockB)\n\(blockC)\n\(blockD)"
    }
    func dayTwo() {
        dayOneIsActivate = false
        dayTwoIsActivate = true
        block = "Block E\nBlock F\nBlock G\nBlock H"
        block_content = "\(blockE)\n\(blockF)\n\(blockG)\n\(blockH)"
    }
    func regular() {
        time = ("8:30 - 9:50\n10:00 - 11:20\n11:30 - 12:50\n12:50 - 13:35\n13:40 - 15:00")
        content = ("Block A/E\nBlock B/F\nBlock C/G\nLunch\nBlock D/H")
        regularIsActivate = true
        pltIsActivate = false
        collabIsActivate = false
    }
    func plt() {
        time = ("8:30 - 9:38\n9:43 - 10:31\n10:41 - 11:49\n11:49 - 12:34\n12:34 - 13:42\n13:52 - 15:00")
        content = ("Block A/E\nPLT\nBlock B/F\nLunch\nBlock C/G\nBlock D/H")
        regularIsActivate = false
        pltIsActivate = true
        collabIsActivate = false
    }
    func collab() {
        time = ("8:30 - 9:30\n9:35 - 10:40\n10:50 - 11:55\n11:55 - 12:40\n12:40 - 13:45\n13:55 - 15:00")
        content = ("Collab\nBlock A/E\nBlock B/F\nLunch\nBlock C/G\nBlock D/H")
        regularIsActivate = false
        pltIsActivate = false
        collabIsActivate = true
    }
    func loadSchedule(for day: String) -> String {
        guard let fileURL = Bundle.main.url(forResource: "calendar", withExtension: "csv"),
        let fileContents = try? String(contentsOf: fileURL, encoding: .utf8) else {
            return "Cannot load schedule"
        }
        let lines = fileContents.split(separator: "\n")
        for line in lines {
            let parts = line.split(separator: ":", maxSplits: 1)
            if parts.count == 2 {
                let date = parts[0].trimmingCharacters(in: .whitespaces)
                let schedule = parts[1].trimmingCharacters(in: .whitespaces)
                if date == day {
                    return schedule
                }
            }
        }
        return "No Class In Session"
    }
}

struct ScheduleSetupView: View {
    @State private var localBlockA: String = ""
    @State private var localBlockB: String = ""
    @State private var localBlockC: String = ""
    @State private var localBlockD: String = ""
    @State private var localBlockE: String = ""
    @State private var localBlockF: String = ""
    @State private var localBlockG: String = ""
    @State private var localBlockH: String = ""
    @AppStorage("blockA") private var blockA: String = ""
    @AppStorage("blockB") private var blockB: String = ""
    @AppStorage("blockC") private var blockC: String = ""
    @AppStorage("blockD") private var blockD: String = ""
    @AppStorage("blockE") private var blockE: String = ""
    @AppStorage("blockF") private var blockF: String = ""
    @AppStorage("blockG") private var blockG: String = ""
    @AppStorage("blockH") private var blockH: String = ""
    @State private var courses: [String] = []
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Form {
                    pickerRow(title: "Block A", selection: $localBlockA)
                    pickerRow(title: "Block B", selection: $localBlockB)
                    pickerRow(title: "Block C", selection: $localBlockC)
                    pickerRow(title: "Block D", selection: $localBlockD)
                    pickerRow(title: "Block E", selection: $localBlockE)
                    pickerRow(title: "Block F", selection: $localBlockF)
                    pickerRow(title: "Block G", selection: $localBlockG)
                    pickerRow(title: "Block H", selection: $localBlockH)
                }
                .navigationTitle("Student Schedule")
                .onAppear {
                    courses = loadClasses()
                    localBlockA = blockA
                    localBlockB = blockB
                    localBlockC = blockC
                    localBlockD = blockD
                    localBlockE = blockE
                    localBlockF = blockF
                    localBlockG = blockG
                    localBlockH = blockH
                }
                let allBlocksFilled = !localBlockA.isEmpty &&
                                      !localBlockB.isEmpty &&
                                      !localBlockC.isEmpty &&
                                      !localBlockD.isEmpty &&
                                      !localBlockE.isEmpty &&
                                      !localBlockF.isEmpty &&
                                      !localBlockG.isEmpty &&
                                      !localBlockH.isEmpty
                Button(action: {
                    blockA = localBlockA
                    blockB = localBlockB
                    blockC = localBlockC
                    blockD = localBlockD
                    blockE = localBlockE
                    blockF = localBlockF
                    blockG = localBlockG
                    blockH = localBlockH
                    dismiss()
                }) {
                    Text("Save")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(allBlocksFilled ? Color.blue : Color.blue.opacity(0.5))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                        .padding(.horizontal)
                        .padding(.bottom, 10)
                }
                .disabled(!allBlocksFilled)
            }
        }
    }
    func pickerRow(title: String, selection: Binding<String>) -> some View {
        Picker(title, selection: selection) {
            Text("Select a class…").tag("")
            ForEach(courses, id: \.self) { course in
                Text(course).tag(course)
            }
        }
    }
    func loadClasses() -> [String] {
        guard let fileURL = Bundle.main.url(forResource: "courses", withExtension: "csv") else { return [] }
        do {
            let content = try String(contentsOf: fileURL, encoding: .utf8)
            return content.components(separatedBy: .newlines).filter { !$0.isEmpty }
        } catch {
            return []
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        return WKWebView()
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {
        uiView.load(URLRequest(url: url))
    }
}

struct PLTView: View {
    var body: some View {
        WebView(url: URL(string: "https://bcsd38.sharepoint.com/sites/richmondsecondaryplt")!)
            .navigationTitle("PLT Sign Up")
            .navigationBarTitleDisplayMode(.inline)
    }
}
    
struct LockerView: View {
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("lockerNumber") private var storedLockerNumber: String = ""
    @AppStorage("lockerCombination") private var storedLockerCombination: String = ""
    @State private var showSetup: Bool = false
    @State private var showInstructions: Bool = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 20)
                        .frame(height: 220)
                        .foregroundColor(Color.yellow.opacity(0.7))
                        .shadow(color: .gray, radius: 2)
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                if !storedLockerNumber.isEmpty {
                                    Text("Locker Number")
                                    .font(.title2)
                                }
                                Spacer()
                                Button(action: {
                                    showSetup = true
                                }) {
                                    Image(systemName: "pencil")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                }
                                Button(action: {
                                    showInstructions = true
                                }) {
                                    Image(systemName: "questionmark.circle")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                }
                            }
                            .padding([.top, .leading, .trailing])
                            if !storedLockerNumber.isEmpty {
                                Text("\(storedLockerNumber)")
                                    .font(.system(size: 48))
                                    .fontWeight(.bold)
                                    .padding(.leading)
                                Text("Locker Combination")
                                    .font(.title2)
                                    .padding(.leading)
                                    .padding(.top, 10)
                                Text("\(storedLockerCombination)")
                                    .font(.system(size: 48))
                                    .fontWeight(.bold)
                                    .padding(.leading)
                            } else {
                                Text("Setup a new locker")
                                    .font(.title)
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity, maxHeight: 120, alignment: .center)
                            }
                        }
                    }
                    .padding([.top, .leading, .trailing])
                    Spacer()
                }
            }
            .navigationTitle("Locker")
            .sheet(isPresented: $showSetup) {
                LockerSetupView()
            }
            .sheet(isPresented: $showInstructions) {
                LockerInstructionsView()
            }
        }
    }
}

struct LockerSetupView: View {
    @State private var lockerNumber: String = ""
    @State private var lockerCombination: String = ""
    @AppStorage("lockerNumber") private var storedLockerNumber: String = ""
    @AppStorage("lockerCombination") private var storedLockerCombination: String = ""
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Form {
                    Section(header: Text("Locker Information").padding(.leading, -15)) {
                        TextField("Locker Number", text: $lockerNumber)
                        .keyboardType(.numberPad)
                        .onChange(of: lockerNumber) {
                            newValue, _ in lockerNumber = formatLockerNumber(input: newValue)
                        }
                        TextField("Locker Combination (xx-xx-xx)", text: $lockerCombination)
                        .keyboardType(.numberPad)
                        .onChange(of: lockerCombination) {
                            newValue, _ in lockerCombination = formatLockerCombination(input: newValue)
                        }
                    }
                }
                Button(action: {
                    saveAndDismiss()
                }) {
                    Text("Save")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(lockerNumber.isEmpty || lockerCombination.count < 8 ? Color.blue.opacity(0.5) : Color.blue)
                        .cornerRadius(12)
                        .shadow(radius: 2)
                        .padding(.horizontal)
                        .padding(.bottom, 10)
                }
                .disabled(lockerNumber.isEmpty || lockerCombination.count < 8)
            }.navigationTitle("Setup Locker")
        }
    }
    private func saveAndDismiss() {
        storedLockerNumber = lockerNumber
        storedLockerCombination = lockerCombination
        dismiss()
    }
    func formatLockerNumber(input: String) -> String {
        let digits = input.filter { $0.isNumber }
        let result = String(digits.prefix(4))
        return result
    }
    func formatLockerCombination(input: String) -> String {
        let digits = input.filter { $0.isNumber }
        let limited = String(digits.prefix(6))
        var result = ""
        for (index, char) in limited.enumerated() {
            if index == 2 || index == 4 {
                result.append("-")
            }
            result.append(char)
        }
        return result
    }
}

struct LockerInstructionsView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ZStack (alignment: .bottom) {
                Form {
                    Text("1. Turn right 3 times. Stop at the first number.\n2. Turn left one full turn passing the first number to stop at the second number.\n3. Turn right and stop at the third number.\n4. Pull the shackle.")
                    .padding(.vertical, 10)
                }
                .navigationTitle("Instructions")
                Button(action: {
                    dismiss()
                }) {
                    Text("Done")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
