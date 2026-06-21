import SwiftUI

// SVG Parser
struct InteractiveIndiaMap: View {
    let states: [StateRegion]
    var onStateTapped: (String) -> Void
    
    // Boundaries
    @State private var mapBounds: CGRect = .zero
    @State private var isLoaded = false
    @State private var tappedStateID: String? = nil
    @State private var zoomingStateID: String? = nil
    
    // Colors
    private func fillColor(for stateID: String) -> Color {
        if stateID == "PB" {
            return Color(hex: "E9C46A") ?? .orange
        }
        if stateID == "WB" {
            return Color(hex: "F2C4A2") ?? .pink
        }
        
        // Validation
        let colors: [Color] = [
            Color(hex: "E2725B") ?? .orange, // Terracotta Red
            Color(hex: "FFC107") ?? .yellow, // Mango Yellow
            Color(hex: "4FA777") ?? .green,  // Vibrant Muted Green
            Color(hex: "D4A373") ?? .brown,  // Sand/Tan
            Color(hex: "F28F3B") ?? .orange, // Bright Saffron
            Color(hex: "588157") ?? .green,  // Mehendi Green
            Color(hex: "F4A261") ?? .orange, // Muted Marigold
            Color(hex: "E9C46A") ?? .yellow, // Light Mustard
            Color(hex: "2A9D8F") ?? .teal,   // Deep Teal
            Color(hex: "E76F51") ?? .red,    // Brick Red
            Color(hex: "A3B18A") ?? .green,  // Sage
            Color(hex: "CB997E") ?? .brown,  // Warm Dust
            Color(hex: "F4D06F") ?? .yellow, // Bright Sand
            Color(hex: "9D8189") ?? .purple, // Muted Rose
            Color(hex: "81B29A") ?? .teal    // Soft Teal
        ]
        
        
        let colorSeedID = (stateID == "LA") ? "JK" : stateID
        
        
        let seed = colorSeedID.utf8.reduce(0) { $0 + Int($1) } * 17
        return colors[seed % colors.count]
    }
    
    
    private func isStateActive(_ stateID: String) -> Bool {
        return true
    }
    
    private func computeMapBounds() {
        var minX: CGFloat = 100000
        var minY: CGFloat = 100000
        var maxX: CGFloat = -100000
        var maxY: CGFloat = -100000
        
        for (stateID, pathString) in StatePathData.paths {
            let path = parseSVGPath(stateID: stateID, pathString: pathString)
            let bounds = path.boundingRect
            if bounds.minX < minX { minX = bounds.minX }
            if bounds.minY < minY { minY = bounds.minY }
            if bounds.maxX > maxX { maxX = bounds.maxX }
            if bounds.maxY > maxY { maxY = bounds.maxY }
        }
        
       
        if minX >= maxX || minY >= maxY {
            mapBounds = CGRect(x: 0, y: 0, width: 800, height: 800) // Safe fallback
        } else {
            // Padding
            let padding: CGFloat = 10
            mapBounds = CGRect(x: minX - padding, y: minY - padding, width: maxX - minX + (padding * 2), height: maxY - minY + (padding * 2))
        }
        isLoaded = true
    }
    
    var body: some View {
        GeometryReader { geometry in
            if isLoaded {
                // Scale
                let mapW = max(mapBounds.width, 1)
                let mapH = max(mapBounds.height, 1)
                let scaleX = geometry.size.width / mapW
                let scaleY = geometry.size.height / mapH
                let scale = max(min(scaleX, scaleY), 0.0001) // Prevent completely zero scale
                
                // Guard
                let offsetX = (geometry.size.width - (mapW * scale)) / 2
                let offsetY = (geometry.size.height - (mapH * scale)) / 2
                
                // Math
                let activeCenter = zoomingStateID != nil ? getCenter(for: zoomingStateID!, mapBounds: mapBounds, scale: scale, offset: CGSize(width: offsetX, height: offsetY)) : CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                let scaleModifier: CGFloat = zoomingStateID != nil ? 15.0 : 1.0
                let dx = zoomingStateID != nil ? (geometry.size.width / 2 - activeCenter.x) * scaleModifier : 0
                let dy = zoomingStateID != nil ? (geometry.size.height / 2 - activeCenter.y) * scaleModifier : 0

                ZStack {

                    ForEach(Array(StatePathData.paths.keys).filter { $0 != "JK" && $0 != "LA" }, id: \.self) { stateID in
                        if let pathString = StatePathData.paths[stateID] {
                            StateShape(
                                stateID: stateID,
                                pathString: pathString,
                                mapBounds: mapBounds,
                                scale: scale,
                                offset: CGSize(width: offsetX, height: offsetY)
                            )
                            .fill(fillColor(for: stateID))
                            .overlay(
                                StateShape(
                                    stateID: stateID,
                                    pathString: pathString,
                                    mapBounds: mapBounds,
                                    scale: scale,
                                    offset: CGSize(width: offsetX, height: offsetY)
                                )
                                .stroke(Color(hex: "4A3219") ?? .black, lineWidth: 1.5)
                            )
                            .shadow(color: Color.black.opacity(0.3), radius: tappedStateID == stateID ? 10 : 2, x: 2, y: tappedStateID == stateID ? 10 : 2)
                            .scaleEffect(tappedStateID == stateID ? 1.05 : 1.0)
                            .zIndex(tappedStateID == stateID ? 10 : 0)
                            .onTapGesture {
                                #if canImport(UIKit)
                                let impactMed = UIImpactFeedbackGenerator(style: .medium)
                                impactMed.impactOccurred()
                                #endif
                                
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    tappedStateID = stateID
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation(.easeIn(duration: 0.6)) {
                                        zoomingStateID = stateID
                                    }
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                    onStateTapped(stateID)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                        tappedStateID = nil
                                        zoomingStateID = nil
                                    }
                                }
                            }
                        }
                    }
                    
                    ZStack {
                        ForEach(["JK", "LA"], id: \.self) { stateID in
                            if let pathString = StatePathData.paths[stateID] {
                                StateShape(
                                    stateID: stateID,
                                    pathString: pathString,
                                    mapBounds: mapBounds,
                                    scale: scale,
                                    offset: CGSize(width: offsetX, height: offsetY)
                                )
                                .fill(fillColor(for: stateID))
                                
                                .scaleEffect(tappedStateID == stateID ? 1.05 : 1.0)
                                .zIndex(tappedStateID == stateID ? 10 : 0)
                                .onTapGesture {
                                                                        #if canImport(UIKit)
                                    let impactMed = UIImpactFeedbackGenerator(style: .medium)
                                    impactMed.impactOccurred()
                                    #endif
                                    
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                        tappedStateID = stateID
                                    }
                                    
                                  
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        withAnimation(.easeIn(duration: 0.6)) {
                                            zoomingStateID = stateID
                                        }
                                    }
                                    
                          
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                        onStateTapped(stateID)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                            tappedStateID = nil
                                            zoomingStateID = nil
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .compositingGroup()
                    .shadow(color: Color.black.opacity(0.3), radius: 2, x: 2, y: 2)
                    
                    gameSceneBadges(mapBounds: mapBounds, scale: scale, offsetX: offsetX, offsetY: offsetY)
                    
                }
                .scaleEffect(scaleModifier, anchor: .center)
                .offset(x: dx, y: dy)
                .opacity(zoomingStateID != nil ? 0.0 : 1.0) // Fade the map completely into the color to act as a transition
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear {
                  
                        DispatchQueue.global(qos: .userInitiated).async {
                            computeMapBounds()
                        }
                    }
            }
        }
        .aspectRatio(max(mapBounds.width, 1) / max(mapBounds.height, 1), contentMode: .fit)
    }
    
    @ViewBuilder
    private func gameSceneBadges(mapBounds: CGRect, scale: CGFloat, offsetX: CGFloat, offsetY: CGFloat) -> some View {
        let pbCenter = getCenter(for: "PB", mapBounds: mapBounds, scale: scale, offset: CGSize(width: offsetX, height: offsetY))
        let wbCenterRaw = getCenter(for: "WB", mapBounds: mapBounds, scale: scale, offset: CGSize(width: offsetX, height: offsetY))
        
        // Shift WB's center down and slightly left to position it visually in the wider southern region
        let wbCenter = CGPoint(x: wbCenterRaw.x - 2 * scale, y: wbCenterRaw.y + 25 * scale)
        
        ZStack {
            if StatePathData.paths["PB"] != nil {
                Circle()
                    .fill(Color(hex: "E9C46A") ?? .yellow) // Spicy dishes indicator
                    .overlay(Circle().stroke(Color.orange.opacity(0.8), lineWidth: 2))
                    .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                    .frame(width: 14, height: 14)
                    .position(pbCenter)
                    .allowsHitTesting(false) // Let taps pass perfectly through to the state below
            }
            
            if StatePathData.paths["WB"] != nil {
                Circle()
                    .fill((Color(hex: "F2C4A2") ?? .pink).opacity(0.9)) // Sweet dishes indicator
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                    .frame(width: 14, height: 14)
                    .position(wbCenter)
                    .allowsHitTesting(false)
            }
        }
    }
    
    private func getCenter(for stateID: String, mapBounds: CGRect, scale: CGFloat, offset: CGSize) -> CGPoint {
        guard let pathString = StatePathData.paths[stateID] else { return .zero }
        let path = parseSVGPath(stateID: stateID, pathString: pathString)
        let bounds = path.boundingRect
        
        let centerX = bounds.midX
        let centerY = bounds.midY
        
        let x1 = centerX - mapBounds.minX
        let y1 = centerY - mapBounds.minY
        
        let x2 = x1 * scale
        let y2 = y1 * scale
        
        let finalX = x2 + offset.width
        let finalY = y2 + offset.height
        
        return CGPoint(x: finalX, y: finalY)
    }
}

struct StateShape: Shape {
    let stateID: String
    let pathString: String
    let mapBounds: CGRect
    let scale: CGFloat
    let offset: CGSize
    
    func path(in rect: CGRect) -> Path {
        if scale <= 0 || scale.isNaN || scale.isInfinite {
            return Path()
        }
        
        let p = parseSVGPath(stateID: stateID, pathString: pathString)
        
        // Normalize based on global map bounds
        var transform = CGAffineTransform(translationX: -mapBounds.minX, y: -mapBounds.minY)
        
        // Scale to fit available size
        transform = transform.scaledBy(x: scale, y: scale)
        
        transform = transform.translatedBy(x: offset.width / scale, y: offset.height / scale)
        
        return p.applying(transform)
    }
}

// Global Parser Function Setup + Cache
private var _parsedPathCache: [String: Path] = [:]

func parseSVGPath(stateID: String, pathString: String) -> Path {
    // Return instantly from cache if possible
    if let cached = _parsedPathCache[stateID] {
        return cached
    }
    
    var path = Path()
    var processedString = ""
    var prevChar = Character(" ")
    
    for char in pathString {
        if char.isLetter && char != "e" && char != "E" {
            if prevChar != " " { processedString.append(" ") }
            processedString.append(char)
            processedString.append(" ")
        } else if char == "-" && prevChar != "e" && prevChar != "E" && prevChar != " " {
            processedString.append(" -")
        } else {
            processedString.append(char)
        }
        prevChar = char
    }
    
    let tokens = processedString.split(whereSeparator: { $0.isWhitespace || $0 == "," })
        .map(String.init)
    
    var i = 0
    var currentPoint = CGPoint.zero
    var currentCommand = ""
    
    while i < tokens.count {
        let token = tokens[i]
        
        if let firstChar = token.first, firstChar.isLetter, firstChar != "e", firstChar != "E" {
            currentCommand = token
            i += 1
        }
        
        switch currentCommand {
        case "M", "m":
            guard i + 1 < tokens.count, let x = Double(tokens[i]), let y = Double(tokens[i+1]) else { i += 1; continue }
            currentPoint = currentCommand == "M" ? CGPoint(x: x, y: y) : CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
            path.move(to: currentPoint)
            i += 2
            currentCommand = currentCommand == "M" ? "L" : "l"
            
        case "L", "l":
            guard i + 1 < tokens.count, let x = Double(tokens[i]), let y = Double(tokens[i+1]) else { i += 1; continue }
            currentPoint = currentCommand == "L" ? CGPoint(x: x, y: y) : CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
            path.addLine(to: currentPoint)
            i += 2
            
        case "H", "h":
            guard i < tokens.count, let x = Double(tokens[i]) else { i += 1; continue }
            currentPoint = currentCommand == "H" ? CGPoint(x: x, y: currentPoint.y) : CGPoint(x: currentPoint.x + x, y: currentPoint.y)
            path.addLine(to: currentPoint)
            i += 1
            
        case "V", "v":
            guard i < tokens.count, let y = Double(tokens[i]) else { i += 1; continue }
            currentPoint = currentCommand == "V" ? CGPoint(x: currentPoint.x, y: y) : CGPoint(x: currentPoint.x, y: currentPoint.y + y)
            path.addLine(to: currentPoint)
            i += 1
            
        case "C", "c":
            guard i + 5 < tokens.count,
                  let cp1x = Double(tokens[i]), let cp1y = Double(tokens[i+1]),
                  let cp2x = Double(tokens[i+2]), let cp2y = Double(tokens[i+3]),
                  let x = Double(tokens[i+4]), let y = Double(tokens[i+5]) else { i += 1; continue }
            
            let cp1 = currentCommand == "C" ? CGPoint(x: cp1x, y: cp1y) : CGPoint(x: currentPoint.x + cp1x, y: currentPoint.y + cp1y)
            let cp2 = currentCommand == "C" ? CGPoint(x: cp2x, y: cp2y) : CGPoint(x: currentPoint.x + cp2x, y: currentPoint.y + cp2y)
            currentPoint = currentCommand == "C" ? CGPoint(x: x, y: y) : CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
            
            path.addCurve(to: currentPoint, control1: cp1, control2: cp2)
            i += 6
            
        case "Z", "z":
            path.closeSubpath()
            
        default:
            i += 1
        }
    }
    
    _parsedPathCache[stateID] = path
    return path
}
