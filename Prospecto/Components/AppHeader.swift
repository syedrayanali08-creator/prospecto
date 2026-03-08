import SwiftUI

struct AppHeader: View {
    var showSubtitle: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.smallSpacing) {
            HStack(spacing: 12) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 38, height: 38)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                
                Text("Prospecto")
                    .font(Typography.logoText)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            
            if showSubtitle {
                Text("Find Scholarships.\nEliminate Student Debt.")
                    .font(Typography.largeTitle)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 1)
    }
}

#Preview {
    AppHeader()
        .padding()
        .background(Theme.Colors.background)
}
