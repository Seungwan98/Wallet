import SwiftUI

struct DropDownMenu: View {

  let options: [String]

  let height: CGFloat = 50          // ✅ 기준 높이
  let horizontalPadding: CGFloat = 16
  var maxItemDisplayed: Int = 3

  @Binding var selectedOptionIndex: Int
  @Binding var showDropdown: Bool

  var body: some View {

    VStack(spacing: 0) {

      // 🔽 Selected item (항상 높이 50)
      Button {
        withAnimation {
          showDropdown.toggle()
        }
      } label: {
        HStack {
          Text(options[selectedOptionIndex])
            .lineLimit(1)
          Spacer()
          Image(systemName: "chevron.down")
            .rotationEffect(.degrees(showDropdown ? 180 : 0))
        }
        .padding(.horizontal, horizontalPadding)
        .frame(height: height)              // ⭐️ 핵심
      }

      // 🔽 Dropdown list
      if showDropdown {

        let scrollViewHeight: CGFloat =
          options.count > maxItemDisplayed
          ? height * CGFloat(maxItemDisplayed)
          : height * CGFloat(options.count)

        ScrollViewReader { proxy in
          ScrollView {
            LazyVStack(spacing: 0) {
              ForEach(options.indices, id: \.self) { index in
                Button {
                  withAnimation {
                    selectedOptionIndex = index
                    showDropdown = false
                  }
                } label: {
                  HStack {
                    Text(options[index])
                      .lineLimit(1)
                    Spacer()
                    if index == selectedOptionIndex {
                      Image(systemName: "checkmark.circle.fill")
                    }
                  }
                  .padding(.horizontal, horizontalPadding)
                  .frame(height: height)     // ⭐️ 리스트도 동일
                }
                .id(index)
              }
            }
          }
          .frame(height: scrollViewHeight)
          .onAppear {
            DispatchQueue.main.async {
              proxy.scrollTo(selectedOptionIndex, anchor: .top)
            }
          }
        }
      }
    }
    .frame(maxWidth: .infinity)
    .foregroundColor(.white)
    .zIndex(100)
  }
}
