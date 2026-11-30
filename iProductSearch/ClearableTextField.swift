//
//  ClearableTextField.swift
//  iProductSearch
//
//  Created by Ilanchezhian Kuppusamy on 30/11/26.
//

import SwiftUI

struct ClearableTextField<Field: Hashable>: View {
    private let title: String
    @Binding private var text: String
    private var focusState: FocusState<Field?>.Binding?
    private let equalsField: Field?
    private let clearAccessibilityLabel: String
    private var keyboardType: UIKeyboardType = .default
    private var autocapitalization: TextInputAutocapitalization = .sentences
    private var submitLabel: SubmitLabel = .return
    private var onSubmit: (() -> Void)?

    init(
        _ title: String,
        text: Binding<String>,
        focusState: FocusState<Field?>.Binding? = nil,
        equals equalsField: Field? = nil,
        clearAccessibilityLabel: String = "Clear text"
    ) {
        self.title = title
        self._text = text
        self.focusState = focusState
        self.equalsField = equalsField
        self.clearAccessibilityLabel = clearAccessibilityLabel
    }

    var body: some View {
        HStack(spacing: 6) {
            fieldView
                .keyboardType(keyboardType)
                .textInputAutocapitalization(autocapitalization)
                .submitLabel(submitLabel)
                .onSubmit {
                    onSubmit?()
                }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearAccessibilityLabel)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(.quaternary, lineWidth: 1)
        )
    }

    @ViewBuilder
    private var fieldView: some View {
        if let focusState, let equalsField {
            TextField(title, text: $text)
                .focused(focusState, equals: equalsField)
        } else {
            TextField(title, text: $text)
        }
    }

    func keyboardType(_ type: UIKeyboardType) -> Self {
        var copy = self
        copy.keyboardType = type
        return copy
    }

    func textInputAutocapitalization(_ style: TextInputAutocapitalization)
        -> Self
    {
        var copy = self
        copy.autocapitalization = style
        return copy
    }

    func submitLabel(_ label: SubmitLabel) -> Self {
        var copy = self
        copy.submitLabel = label
        return copy
    }

    func onSubmit(perform action: @escaping () -> Void) -> Self {
        var copy = self
        copy.onSubmit = action
        return copy
    }
}
