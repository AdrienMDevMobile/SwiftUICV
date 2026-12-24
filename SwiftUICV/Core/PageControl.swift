import SwiftUI
import UIKit

struct PageControl: UIViewRepresentable {
    let count: Int
    @Binding var page: Int?

    func makeUIView(context: Context) -> UIPageControl {
        let control = UIPageControl()
        control.currentPageIndicatorTintColor = UIColor(.border)
        control.pageIndicatorTintColor = .systemGray
        control.addAction(UIAction { [weak control] _ in
            withAnimation(UIAccessibility.isReduceMotionEnabled ? nil : .default) { page = control?.currentPage }
        }, for: .valueChanged)
        return control
    }

    func updateUIView(_ control: UIPageControl, context: Context) {
        control.numberOfPages = count
        control.currentPage = page ?? 0
    }

    /// Sa hauteur naturelle, 31 pt, est sous la zone tactile minimale.
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIPageControl, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? uiView.intrinsicContentSize.width, height: 44)
    }
}
