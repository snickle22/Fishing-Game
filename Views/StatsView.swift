//
//  StatsView.swift
//  Fishing Game
//
//  Created by Samantha Nickle on 9/16/25.
//

import SwiftUI

struct StatsView: View {
    let stats: [String: FishStats]
    
    var body: some View {
        VStack {
            Text("Fishing Stats")
                .font(.headline)
            List(stats.keys.sorted(), id: \.self) { fishName in
                if let record = stats[fishName] {
                    VStack(alignment: .leading) {
                        Text(fishName)
                            .font(.subheadline)
                        Text("Caught: \(record.count)")
                        if let small = record.smallest,
                           let big = record.largest {
                            Text("Smallest: \(String(format: "%.1f", small)) cm")
                            Text("Largest: \(String(format: "%.1f", big)) cm")
                        }
                    }
                }
            }
        }
    }
}
#Preview {
    StatsView(stats: [:])
}
