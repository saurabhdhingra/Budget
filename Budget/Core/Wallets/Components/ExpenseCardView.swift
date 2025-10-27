struct ExpenseCardView: View {
    var expense: Expense
    @State var showView: Bool = false
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: expense.category.icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 45, height: 45)

            VStack(alignment: .leading, spacing: 8) {
                Text(expense.sentTo)
                    .fontWeight(.bold)
                Text(expense.category.name)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 8) {
                Text("₹ \(expense.amount)")
                    .fontWeight(.bold)
                Text(expense.date.formatted(date: .numeric, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
        .opacity(showView ? 1 : 0)
        .offset(y: showView ? 0 : 20)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(
                    .easeInOut(duration: 0.3).delay(
                        Double(getIndex() ?? 20) * 0.1
                    )
                ) {
                    showView = true
                }
            }
        }
    }

    func getIndex() -> Int? {
        let index =
            expenses.firstIndex { C1 in
                return C1.id == expense.id
            } ?? 0

        return index < 20 ? index : 20
    }
}