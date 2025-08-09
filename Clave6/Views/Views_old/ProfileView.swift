import SwiftUI

struct ProfileView: View {
    let reportID: String
    let nombre: String
    var body: some View {
        VStack(spacing: 20) {
            Text("Mi Perfil")
                .font(.title)
                .bold()
            Text("Nombre: \(nombre)")
            Text("ReportID: \(reportID)")
            Spacer()
        }
        .padding()
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(reportID: "123456", nombre: "Guillermo Silva")
    }
} 




