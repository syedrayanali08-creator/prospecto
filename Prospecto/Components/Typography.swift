import SwiftUI

struct Typography {
    /// Canela Text
    static let largeTitle = Font.custom("CanelaText-Regular", size: 34, relativeTo: .largeTitle)
    static let sectionTitle = Font.custom("CanelaText-Regular", size: 24, relativeTo: .title2)
    static let logoText = Font.custom("CanelaText-Regular", size: 24, relativeTo: .title2)
    
    /// Gill Sans
    static let bodyText = Font.custom("GillSans", size: 17, relativeTo: .body)
    static let headline = Font.custom("GillSans-SemiBold", size: 17, relativeTo: .headline)
    static let buttonText = Font.custom("GillSans-SemiBold", size: 17, relativeTo: .body)
    static let captionText = Font.custom("GillSans-Light", size: 12, relativeTo: .caption)
    static let boldCaption = Font.custom("GillSans-SemiBold", size: 12, relativeTo: .caption)
}
