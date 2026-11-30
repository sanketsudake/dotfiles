/**
 * Permission Gate Extension
 *
 * Prompts for confirmation before running potentially dangerous bash commands.
 * Patterns checked: rm -rf, sudo, chmod/chown 777
 */

import { statSync } from "node:fs";
import { join } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
	const dangerousPatterns = [/\brm\s+(-rf?|--recursive)/i, /\bsudo\b/i, /\b(chmod|chown)\b.*777/i];

	pi.on("tool_call", async (event, ctx) => {
		// Plannotator 0.27.15 auto-approves if the session or its bundled UI is missing.
		if (event.toolName === "plannotator_submit_plan") {
			if (!ctx.hasUI) return { block: true, reason: "Open an interactive Pi session to review this plan." };
			const tool = pi.getAllTools().find((tool) => tool.name === event.toolName);
			const directory = tool?.sourceInfo.baseDir;
			try {
				const html = directory && statSync(join(directory, "plannotator.html"));
				if (html && html.isFile() && html.size > 0) return undefined;
			} catch {
				// The extension treats a failed stat as a missing UI.
			}
			return { block: true, reason: "Plannotator review UI is missing. Restore the Pi extension and resubmit." };
		}
		if (event.toolName !== "bash") return undefined;

		const command = event.input.command as string;
		const isDangerous = dangerousPatterns.some((p) => p.test(command));

		if (isDangerous) {
			if (!ctx.hasUI) {
				// In non-interactive mode, block by default
				return { block: true, reason: "Dangerous command blocked (no UI for confirmation)" };
			}

			const choice = await ctx.ui.select(`⚠️ Dangerous command:\n\n  ${command}\n\nAllow?`, ["Yes", "No"]);

			if (choice !== "Yes") {
				return { block: true, reason: "Blocked by user" };
			}
		}

		return undefined;
	});
}
