//
/*
 * Backpack - Skyscanner's Design System
 *
 * Copyright © 2022 Skyscanner Ltd. All rights reserved.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import SwiftUI
import Backpack_SwiftUI

struct ButtonsPlaygroundView: View {
    @State var times = 0
    @State var enabled = true
    @State var loading = false
    @State var title: String = "Click Me"
    @State var trailingIcon = true
    @State var buttonType: Backpack_SwiftUI.BPKButton.Style = .primary
    
    private var toggles: some View {
        VStack {
            Toggle("Enabled", isOn: $enabled)
            Toggle("Loading", isOn: $loading)
            Toggle("Icon Position", isOn: $trailingIcon)
            HStack {
                Text("Change Title")
                TextField("Title", text: $title)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }
    
    private var exampleButtons: some View {
        HStack {
            Spacer()
            BPKButton(
                title,
                icon: BPKButton.Icon(icon: .plus, position: trailingIcon ? .trailing : .leading),
                loading: $loading,
                enabled: $enabled,
                size: .default
            ) { times += 1 }
            .buttonStyle(buttonType)
            Spacer()
            BPKButton(
                title,
                icon: BPKButton.Icon(icon: .plus, position: trailingIcon ? .trailing : .leading),
                loading: $loading,
                enabled: $enabled,
                size: .large
            ) { times += 1 }
            .buttonStyle(buttonType)
            Spacer()
        }
        .padding()
        .background(background)
    }
    
    private var background: Backpack_SwiftUI.BPKColor {
        let isOnDarkStyle = buttonType == .primaryOnDark
        || buttonType == .secondaryOnDark
        || buttonType == .linkOnDark
        let isOnLightStyle = buttonType == .primaryOnLight
        return isOnDarkStyle ? .surfaceContrastColor : isOnLightStyle ? .textOnDarkColor : .canvasColor
    }
    
    private var stylesPicker: some View {
        Picker("Style", selection: $buttonType) {
            Text("Primary").tag(BPKButton.Style.primary)
            Text("Primary On Light").tag(BPKButton.Style.primaryOnLight)
            Text("Primary On Dark").tag(BPKButton.Style.primaryOnDark)
            Text("Destructive").tag(BPKButton.Style.destructive)
            Text("Featured").tag(BPKButton.Style.featured)
            Text("Secondary").tag(BPKButton.Style.secondary)
            Text("Secondry On Dark").tag(BPKButton.Style.secondaryOnDark)
            Text("Secondary On Contrast").tag(BPKButton.Style.secondaryOnContrast)
            Text("Link").tag(BPKButton.Style.link)
            Text("Link On Dark").tag(BPKButton.Style.linkOnDark)
            Text("Loyalty").tag(BPKButton.Style.loyalty)
        }
        .pickerStyle(.inline)
    }
    
    var body: some View {
        VStack {
            toggles
            Text("Tapped \(times) times")
            Spacer()
            exampleButtons
            Spacer()
            stylesPicker
        }
        .padding()
    }
}
struct ButtonsPlaygroundView_Previews: PreviewProvider {
    static var previews: some View {
        ButtonsPlaygroundView()
    }
}
