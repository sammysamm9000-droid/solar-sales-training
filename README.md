# Solar Sales Training

A Clarity smart contract for managing solar sales education programs. Students enroll, complete training modules, earn scores, and receive certifications when they reach proficiency thresholds.

## How It Works

The training-platform contract tracks student enrollment and module completion. Each module has a minimum required score, and students must achieve passing scores to get credit. After completing enough modules (default threshold is 4), students automatically earn certification status. The contract owner adds new modules as the curriculum expands.

## Implementation Details

Built with three main Clarity maps: enrollments for student records, module-progress for tracking individual module completion, and module-content for curriculum data. The complete-module function validates scores, updates progress, and awards certifications automatically when thresholds are met.
