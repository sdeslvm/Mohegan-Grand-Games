import Foundation
import SwiftUI

struct MoheganEntryScreen: View {
    @StateObject private var loader: MoheganWebLoader

    init(loader: MoheganWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            MoheganWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                MoheganProgressIndicator(value: percent)
            case .failure(let err):
                MoheganErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                MoheganOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct MoheganProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            MoheganLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct MoheganErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct MoheganOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
