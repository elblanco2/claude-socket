import SwiftUI

struct ConnectionStatusView: View {
    let state: ConnectionState

    var body: some View {
        HStack {
            Circle()
                .fill(state.color)
                .frame(width: 10, height: 10)
            
            Text(state.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        .background(Color(.systemGray5))
        .cornerRadius(8)
    }
}

struct ConnectionStatusView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 10) {
            ConnectionStatusView(state: .connected)
            ConnectionStatusView(state: .connecting)
            ConnectionStatusView(state: .disconnected)
            ConnectionStatusView(state: .error("Network timed out"))
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
