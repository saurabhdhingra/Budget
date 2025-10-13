struct VstackToHstackAnimation: View {
    // 2. A state variable to toggle between the two layouts
    let isHorizontal : Bool
    
    // 1. A namespace to identify the views for the animation
    @Namespace private var shapeNamespace

    var body: some View {
        VStack {
            // 3. An if/else block to switch between the VStack and HStack
            if isHorizontal {
                // The HORIZONTAL arrangement
                HStack {
                    content
                }
            } else {
                // The VERTICAL arrangement
                VStack {
                    content
                }
            }
        }
       
    }
    
    // A computed property for the shared subviews to avoid code repetition
    @ViewBuilder
    private var content: some View {
        // 4. Apply the matchedGeometryEffect to each subview
        RoundedRectangle(cornerRadius: 15)
            .fill(Color.blue)
            .frame(width: 100, height: 100)
            .matchedGeometryEffect(id: "box1", in: shapeNamespace)

        RoundedRectangle(cornerRadius: 15)
            .fill(Color.red)
            .frame(width: 100, height: 100)
            .matchedGeometryEffect(id: "box2", in: shapeNamespace)
    }
}