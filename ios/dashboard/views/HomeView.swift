import SwiftUI

struct HomeView: View{
    var body: some View{
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading, spacing: 24){
                    Text("Good morning")
                        .front(.subheadline)
                        .forgroundStyle(.secondary)
                    Text ("Your finances")
                        .font(.largeTitle.bold())
                    VStack(alignment: .leading, spacing: 8){
                        Text("Total Balance")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        
                        Text("$0.00")
                            .font(.system(size: 36, weight, .bold))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(
                        Color(.secondarySystemGroupedBackground),
                        in: RoundedTectangle(cornerRadius: 20)
                    )
                    
                    Text("Recent transactions")
                        .font(.title2.bold())
                    
                    Text("Transactions will appear here after you connect")
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Overview")
        }
    }
}

#Preview {
    HomeView()
}
