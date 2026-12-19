import Combine
import Foundation
import GameController

/// 监听蓝牙游戏手柄（MFi、Xbox、PlayStation、通用 HID 手柄），
/// 把按键转换成提词器操作。
final class RemoteController: ObservableObject {
    let commands = PassthroughSubject<RemoteCommand, Never>()

    private var observers: [NSObjectProtocol] = []

    init() {
        let center = NotificationCenter.default
        observers.append(center.addObserver(
            forName: .GCControllerDidConnect,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let controller = notification.object as? GCController else { return }
            self?.configure(controller)
        })

        for controller in GCController.controllers() {
            configure(controller)
        }
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    private func send(_ command: RemoteCommand) {
        DispatchQueue.main.async { [weak self] in
            self?.commands.send(command)
        }
    }

    private func configure(_ controller: GCController) {
        if let pad = controller.extendedGamepad {
            bind(extended: pad)
        } else if let pad = controller.gamepad {
            bind(gamepad: pad)
        } else if let pad = controller.microGamepad {
            bind(micro: pad)
        }
    }

    private func bind(extended pad: GCExtendedGamepad) {
        bindButton(pad.buttonA, to: .togglePlay)
        bindButton(pad.buttonB, to: .toggleControls)
        bindButton(pad.buttonX, to: .restart)
        bindButton(pad.leftShoulder, to: .pageBackward)
        bindButton(pad.rightShoulder, to: .pageForward)
        bindButton(pad.dpad.up, to: .speedUp)
        bindButton(pad.dpad.down, to: .speedDown)
        bindButton(pad.dpad.left, to: .seekBackward)
        bindButton(pad.dpad.right, to: .seekForward)
    }

    private func bind(gamepad pad: GCGamepad) {
        bindButton(pad.buttonA, to: .togglePlay)
        bindButton(pad.buttonB, to: .toggleControls)
        bindButton(pad.buttonX, to: .restart)
        bindButton(pad.leftShoulder, to: .pageBackward)
        bindButton(pad.rightShoulder, to: .pageForward)
        bindButton(pad.dpad.up, to: .speedUp)
        bindButton(pad.dpad.down, to: .speedDown)
        bindButton(pad.dpad.left, to: .seekBackward)
        bindButton(pad.dpad.right, to: .seekForward)
    }

    private func bind(micro pad: GCMicroGamepad) {
        bindButton(pad.buttonA, to: .togglePlay)
        bindButton(pad.buttonX, to: .restart)
        bindButton(pad.dpad.up, to: .speedUp)
        bindButton(pad.dpad.down, to: .speedDown)
        bindButton(pad.dpad.left, to: .seekBackward)
        bindButton(pad.dpad.right, to: .seekForward)
    }

    private func bindButton(_ button: GCControllerButtonInput, to command: RemoteCommand) {
        button.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            self?.send(command)
        }
    }
}
