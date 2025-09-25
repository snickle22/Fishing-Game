import SwiftUI
import WatchKit

struct ContentView: View {
    // Game state
    @State private var status = "Flick wrist to cast"
    @State private var isFishing = false
    @State private var fishOnHook = false
    @State private var reelProgress: Double = 0
    @State private var caughtEmoji: String? = nil
    @State private var caughtSize: Double? = nil
    @State private var caughtName: String? = nil
    @State private var stats: [String: FishStats] = [:]

    var body: some View {
        TabView {
            VStack {
                Spacer()
                
                // Status text with fish name on new line
                if let name = caughtName {
                    VStack(spacing: 4) {
                        Text("You caught a")
                            .font(.system(size: 15, weight: .bold))
                            .multilineTextAlignment(.center)
                        Text(name + "!")
                            .font(.system(size: 20, weight: .bold))
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    Text(status)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .minimumScaleFactor(0.5)
                        .padding()
                        .font(.system(size: 16))
                }
                
                // Fish emoji
                if let emoji = caughtEmoji {
                    Text(emoji)
                        .font(.system(size: 60))
                        .padding(.bottom, 2)
                }
                
                // Fish size
                if let size = caughtSize {
                    Text(String(format: "%.1f cm", size))
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.gray)
                        .padding(.bottom, 5)
                }
                
                // Reel progress bar (only visible when fish on hook)
                if fishOnHook {
                    ProgressView(value: reelProgress, total: 100)
                        .progressViewStyle(LinearProgressViewStyle())
                        .padding()
                }
                
                Spacer()
                
                // Bottom-right buttons
                HStack {
                    Spacer()
                    
                    // Restart button if fish caught
                    if caughtEmoji != nil {
                        Button(action: resetGame) {
                            Image(systemName: "arrow.clockwise.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 35, height: 35)
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.trailing, 20)
                        .padding(.bottom, 10)
                    }
                    
                    // Cast button if game not started
                    else if !isFishing {
                        Button(action: castLine) {
                            Image(systemName: "figure.fishing.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 35, height: 35)
                                .foregroundColor(.blue)
                                .padding()
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            // Only enable crown rotation when fish is on hook
            .focusable(fishOnHook)
            .digitalCrownRotation(
                $reelProgress,
                from: 0,
                through: 100,
                by: 1,
                sensitivity: .high,
                isContinuous: false
            )
            .onChange(of: reelProgress) { _, newValue in
                if newValue >= 100 && fishOnHook {
                    catchFish()
                }
            }
            .onAppear {
                startMotionUpdates()
            }
            
            StatsView(stats: stats)
        }
        .tabViewStyle(.page)
    }
    
    // MARK: - Motion Detection
    func startMotionUpdates() {
        let motion = MotionManager.shared
        if motion.isAccelerometerAvailable {
            motion.accelerometerUpdateInterval = 0.1
            motion.startAccelerometerUpdates(to: .main) { data, _ in
                if let accel = data?.acceleration, accel.y > 1.5, !isFishing {
                    castLine()
                }
            }
        }
    }
    
    // MARK: - Game Actions
    func castLine() {
        isFishing = true
        caughtEmoji = nil
        caughtSize = nil
        caughtName = nil
        status = "Line cast! Waiting for a bite..."
        WKInterfaceDevice.current().play(.start)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 3...7)) {
            if isFishing {
                fishOnHook = true
                status = "Fish on! Reel with crown"
                WKInterfaceDevice.current().play(.notification)
            }
        }
    }
    
    func randomFish() -> Fish {
        let roll = Double.random(in: 0...1)
        var total = 0.0
        for fish in fishTypes {
            total += fish.rarity
            if roll <= total {
                return fish
            }
        }
        return fishTypes[0]
    }
    
    func catchFish() {
        let fish = randomFish()
        let size = Double.random(in: 5...50)
        
        caughtName = fish.name
        caughtEmoji = fish.emoji
        caughtSize = size
        fishOnHook = false
        reelProgress = 0
        WKInterfaceDevice.current().play(.success)
        
        // Update stats
        var record = stats[fish.name, default: FishStats()]
        record.count += 1
        record.smallest = min(record.smallest ?? size, size)
        record.largest = max(record.largest ?? size, size)
        stats[fish.name] = record
    }
    
    func resetGame() {
        isFishing = false
        fishOnHook = false
        reelProgress = 0
        caughtSize = nil
        caughtEmoji = nil
        caughtName = nil
        status = "Flick wrist to cast"
    }
}

#Preview {
    ContentView()
}
