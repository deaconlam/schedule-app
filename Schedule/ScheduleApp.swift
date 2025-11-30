import SwiftUI

@main
struct ScheduleApp: App {
    @AppStorage("lockerNumber") private var storedLockerNumber: String = ""
    @AppStorage("lockerCombination") private var storedLockerCombination: String = ""
    @AppStorage("blockA") var blockA:String = ""
    @AppStorage("blockB") var blockB:String = ""
    @AppStorage("blockC") var blockC:String = ""
    @AppStorage("blockD") var blockD:String = ""
    @AppStorage("blockE") var blockE:String = ""
    @AppStorage("blockF") var blockF:String = ""
    @AppStorage("blockG") var blockG:String = ""
    @AppStorage("blockH") var blockH:String = ""
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
