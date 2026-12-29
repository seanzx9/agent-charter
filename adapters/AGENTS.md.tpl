# Project Agent Instructions

## Core Foundation
- **Mandatory first step**: Read `.agent-core/CORE.md` from disk before taking any action. If `.agent-core/CORE.md` is missing, STOP and tell the user.
- **Strictly read-only**: Never modify any file under `.agent-core/`.
- **Precedence**: `User Prompt > This File / Domain Rules > .agent-core/CORE.md`.

## Environment & Commands
- **Target runtime/stack**: <!-- e.g., Python 3.12, Node 22 / TypeScript, Kotlin 2.x / JVM 17 -->
- **Build**: <!-- e.g., npm run build / ./gradlew assembleDebug / cargo build -->
- **Test**: <!-- e.g., pytest / npm test / ./gradlew testDebugUnitTest -->
- **Lint / Typecheck**: <!-- e.g., ruff check / tsc --noEmit / ./gradlew lintDebug -->

## Project-Specific Rules
- <!-- Add domain constraints, architecture rules, or paths to local docs/skills here -->
