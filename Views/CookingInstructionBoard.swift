import SwiftUI

struct CookingInstructionBoard: View {
    @ObservedObject var viewModel: CookingViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Dish Title
            Text(viewModel.dishName)
                .font(.title3.weight(.semibold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Current Instruction
            if !viewModel.currentInstruction.isEmpty {
                Text(viewModel.currentInstruction)
                    .font(.headline) 
                    .fontWeight(.bold) //
                    .foregroundColor(.primary)
                    .padding(.vertical, 4)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .id("instruction-\(viewModel.currentInstruction)") // Force transition on change
            }
            
            // Checklist
            if !viewModel.checklist.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.checklist) { item in
                        HStack(spacing: 12) {
                            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundColor(item.isCompleted ? .green : .secondary)
                                .contentTransition(.symbolEffect(.replace))
                            
                            Text(item.text)
                                .font(.subheadline)
                                .foregroundColor(item.isCompleted ? .secondary : .primary)
                                .strikethrough(item.isCompleted)
                        }
                        .transition(.opacity.combined(with: .move(edge: .leading)))
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20) // Adaptive padding
        .frame(maxWidth: 500) // Max width for iPad
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.currentInstruction)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.checklist)
    }
}

#Preview {
    let vm = CookingViewModel()
    vm.dishName = "Chicken Curry"
    vm.update(instruction: "Add chopped onions to the wok", checklist: ["Onions"])
    
    return ZStack {
        Color.gray.ignoresSafeArea()
        CookingInstructionBoard(viewModel: vm)
    }
}
