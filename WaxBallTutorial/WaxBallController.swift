//
//  WaxBallController.swift
//  WaxBallTutorial
//
//  Created by Kimseoyeon on 8/18/26.
//

import Foundation
import RealityKit

@MainActor
final class WaxBallController {
    private var stages: [Entity] = []
    private var originalScales: [SIMD3<Float>] = []
    private var currentStageIndex = 0
    private var touchBounds: BoundingBox?
    private var squeezeSound: AudioFileResource?
    private var isSqueezeSoundArmed = true
    private var lastSoundPlaybackTime: TimeInterval = 0
    private let minimumSoundInterval: TimeInterval = 0.15

    func connect(to entities: [Entity]) {
        guard entities.count == 4 else {
            return
        }

        stages = entities
        originalScales = entities.map { entity in
            entity.transform.scale
        }
        touchBounds = entities[0].visualBounds(
            relativeTo: nil
        )

        showStage(at: currentStageIndex)
        loadSqueezeSound()
    }

    func isHandTouchingWaxBall(
        jointPositions: [SIMD3<Float>]
    ) -> Bool {
        guard let touchBounds else {
            return false
        }

        let margin = SIMD3<Float>(repeating: 0.12)
        let touchArea = BoundingBox(
            min: touchBounds.min - margin,
            max: touchBounds.max + margin
        )

        return jointPositions.contains { position in
            touchArea.contains(position)
        }
    }

    func reset() {
        guard stages.count == originalScales.count else {
            return
        }

        currentStageIndex = 0
        isSqueezeSoundArmed = true
        lastSoundPlaybackTime = 0

        for (index, stage) in stages.enumerated() {
            stage.transform.scale = originalScales[index]
        }

        showStage(at: currentStageIndex)
    }

    func update(graspProgress: Float) {
        guard stages.count == 4 else {
            return
        }

        let progress = min(max(graspProgress, 0), 1)
        let didBeginSqueeze = updateSqueezeSoundState(
            progress: progress
        )

        // 한 번의 Squeeze마다 파괴 단계를 한 단계만 올립니다.
        let didAdvanceStage =
            didBeginSqueeze && currentStageIndex < 3

        if didAdvanceStage {
            currentStageIndex += 1
        }

        showStage(at: currentStageIndex)

        let deformation = SIMD3<Float>(
            1 + progress * 0.15,
            1 - progress * 0.35,
            1 + progress * 0.15
        )

        stages[currentStageIndex].transform.scale =
            originalScales[currentStageIndex] * deformation

        // 손을 쥐는 순간과 파괴 단계가 올라가는 순간에 재생합니다.
        // 두 사건이 동시에 일어나도 playCrackSound()는 한 번만 호출합니다.
        if didBeginSqueeze || didAdvanceStage {
            playCrackSound()
        }
    }

    private func loadSqueezeSound() {
        let audioURL = Bundle.main.url(
            forResource: "WaxBallSound",
            withExtension: "wav",
            subdirectory: "Audio"
        ) ?? Bundle.main.url(
            forResource: "WaxBallSound",
            withExtension: "wav"
        )

        guard let audioURL else {
            print("❌ WaxBallSound.wav를 찾지 못했습니다.")
            return
        }

        do {
            squeezeSound = try AudioFileResource.load(
                contentsOf: audioURL,
                withName: "WaxBallSound"
            )
            print("✅ WaxBallSound.wav 로드 완료")
        } catch {
            print("❌ WaxBallSound.wav 로드 실패: \(error)")
        }
    }

    private func updateSqueezeSoundState(
        progress: Float
    ) -> Bool {
        if progress <= 0.2 {
            isSqueezeSoundArmed = true
            return false
        }

        guard progress >= 0.55,
              isSqueezeSoundArmed else {
            return false
        }

        isSqueezeSoundArmed = false
        return true
    }

    private func playCrackSound() {
        guard let squeezeSound else {
            return
        }

        let currentTime = ProcessInfo.processInfo.systemUptime

        guard currentTime - lastSoundPlaybackTime
                >= minimumSoundInterval else {
            return
        }

        lastSoundPlaybackTime = currentTime
        stages[currentStageIndex].playAudio(squeezeSound)
    }

    private func showStage(at selectedIndex: Int) {
        for (index, entity) in stages.enumerated() {
            entity.isEnabled = index == selectedIndex
        }
    }
}
