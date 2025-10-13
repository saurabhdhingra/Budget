struct HeaderView: View {

    let height: CGFloat
    let scrollOffset: CGFloat
    let isHorizontal: Bool
    
    

    var body: some View {
        VStack {
            Spacer()
            VstackToHstackAnimation(isHorizontal : isHorizontal)
            
            HStack{
                Spacer()
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color(.darkGray))
                    .frame(width: 120, height: 10)
                    .padding()
                Spacer()
                
                   
            }
            
            .background(UnevenRoundedRectangle(cornerRadii: .init(topLeading: 20, bottomLeading: 0, bottomTrailing: 0, topTrailing: 20)).fill(Color(.systemBackground)))
              
            
        }
        .background(
            Rectangle()
                .fill(Color(.gray))
        ).frame(width: .infinity, height: height)

    }

}