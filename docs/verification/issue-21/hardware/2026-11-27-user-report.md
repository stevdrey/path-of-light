# Issue #21: user-reported keyboard and controller observation

Report received: 2026-11-27. Source: the user's message in the implementation chat. The actual test date was not specified.

## Reported observations

The user reports having tested the level with a keyboard and a controller. Both players were identifiable, and both moved correctly and independently. No failure was reported for these observations.

This is a human-reported physical keyboard + controller observation. It is separate from the synthetic input checks and was not directly witnessed by the agent. It supports player identification and independent movement for this reported device combination.

## Identification and limits

The controller model, operating system, engine/export version, exact scene, and tested commit or source manifest were not supplied. The user called the tested scene a level; this record does not assume which level or practice-room scene was used. The report cannot be attributed to an exact candidate or generalized to other devices or platforms.

The report does not establish two-controller hardware behavior, join/leave, hot-unplug/reconnect, focus loss, jump/crouch/ladder behavior, collision pass-through, save preservation, audio or accessibility results. These were not described in the message and remain unverified by this human observation.

## Relationship to existing evidence

Before recording this report, all file hashes in the November 15 automated manifest `198c3bd18dc7b28853fb93608d432f6ee0bedcae1d7ee50804d106a6084773f4` still matched the workspace. Additional editor-generated script UID files were present. This source check does not identify the build used for the user's test.

The historical [independent revalidation](../independent/revalidation/final-integration-report.md) remains evidence for its recorded candidate and synthetic checks. This later report adds a limited human observation; it does not change that review's scope or clear the outstanding two-controller hardware criterion. Full physical-device validation remains incomplete.

In a subsequent instruction on 2026-11-27, the user explicitly accepted the available evidence for issue closure and requested a PR, keeping physical two-controller validation as a documented non-blocking follow-up. See the [acceptance decision](2026-11-27-acceptance-decision.md). This changes the closure gate, not the observations recorded above.
