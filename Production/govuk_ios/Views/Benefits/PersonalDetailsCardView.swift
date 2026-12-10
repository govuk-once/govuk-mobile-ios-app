import Foundation
import SwiftUI

struct PersonalDetailsCardView: View {
   let fullName: String
   let onViewPersonalDetails: () -> Void

   var body: some View {
       VStack(alignment: .leading, spacing: 16) {
           Text("Personal details")
               .font(Font.govUK.title3Semibold)
               .foregroundColor(Color(UIColor.govUK.text.primary))
               .frame(maxWidth: .infinity, alignment: .leading)
               .accessibilityAddTraits(.isHeader)

           VStack(alignment: .leading, spacing: 0) {
               Text(fullName)
                   .font(Font.govUK.body)
                   .foregroundColor(Color(UIColor.govUK.text.primary))
                   .frame(maxWidth: .infinity, alignment: .leading)

               Divider()
                   .background(Color(UIColor.govUK.strokes.listDivider))
                   .padding(.vertical, 14)

               Button(action: onViewPersonalDetails) {
                   HStack {
                       Text("View your personal details")
                           .font(Font.govUK.body)
                           .foregroundColor(Color(UIColor.govUK.text.link))
                       Spacer()
                       Image(systemName: "chevron.right")
                           .font(Font.govUK.bodySemibold)
                           .foregroundColor(Color(UIColor.govUK.text.iconTertiary))
                   }
                   .contentShape(Rectangle())
               }
               .buttonStyle(.plain)
               .accessibilityElement(children: .combine)
           }
           .padding(20)
           .background(Color(UIColor.govUK.fills.surfaceCardDefault))
           .clipShape(
               RoundedRectangle(
                   cornerRadius: 16,
                   style: .continuous
               )
           )
       }
   }
}
