RedsHouse2F_Script:
	call EnableAutoTextBoxDrawing
	ld hl, RedsHouse2F_ScriptPointers
	ld a, [wRedsHouse2FCurScript]
	cp SCRIPT_REDSHOUSE2F_CHANGE_RED
	jr c, .default
	cp SCRIPT_REDSHOUSE2F_CHANGE_YELLOW + 1
	jr c, .runScript
.default
	xor a
.runScript
	jp CallFunctionInTable

RedsHouse2F_ScriptPointers:
	def_script_pointers
	dw_const RedsHouse2FDefaultScript,     SCRIPT_REDSHOUSE2F_DEFAULT
	dw_const DoRet,                        SCRIPT_REDSHOUSE2F_NOOP
	dw_const RedsHouse2FChangeStyleScript, SCRIPT_REDSHOUSE2F_CHANGE_RED
	dw_const RedsHouse2FChangeStyleScript, SCRIPT_REDSHOUSE2F_CHANGE_GREEN
	dw_const RedsHouse2FChangeStyleScript, SCRIPT_REDSHOUSE2F_CHANGE_YELLOW

RedsHouse2FDefaultScript:
	CheckEvent EVENT_INFORMED_ABOUT_OPTIONS
	ret nz
; if we have not been told already, check if we are near the stairs
	ld hl, CoordsData_NearStairs
	call ArePlayerCoordsInArray ; sets carry if the coordinates are in the array, clears carry if not
	ret nc
; we are near the stairs
	ld a, TEXT_REDSHOUSE2F_OPTIONS
	ldh [hTextID], a
	call DisplayTextID
; boring technical stuff
	SetEvent EVENT_INFORMED_ABOUT_OPTIONS
	ret

CoordsData_NearStairs:
	dbmapcoord  6,  1
	dbmapcoord  7,  2
	db -1 ; end

RedsHouse2FChangeStyleScript:
	call GBFadeOutToBlack
	ld a, [wRedsHouse2FCurScript]
	sub SCRIPT_REDSHOUSE2F_CHANGE_RED
	ld [wPlayerGender], a
	call LoadPlayerSpriteGraphics
	call UpdateSprites
	ld c, 12
	rst _DelayFrames
	call GBFadeInFromBlack
	ld a, SCRIPT_REDSHOUSE2F_DEFAULT
	ld [wRedsHouse2FCurScript], a
	ld a, TEXT_REDSHOUSE2F_DONE
	ldh [hTextID], a
	jp DisplayTextID

RedsHouse2F_TextPointers:
	def_text_pointers
	dw_const RedsHouse2FOptionsText,      TEXT_REDSHOUSE2F_OPTIONS
	dw_const RedsHouse2FWardrobeText,     TEXT_REDSHOUSE2F_WARDROBE
	dw_const RedsHouse2FWardrobeDoneText, TEXT_REDSHOUSE2F_DONE


RedsHouse2FOptionsText:
	text_far _RedsHouse2FOptionsText
	text_end

RedsHouse2FWardrobeText:
	text_asm
	ld hl, .QuestionText
	rst _PrintText
	farcall BoyGirlChoice
	ldh a, [hJoy5]
	bit BIT_B_BUTTON, a
	jr nz, .cancel
	ld a, [wPlayerGender]
	ld b, a
	ld a, [wCurrentMenuItem]
	cp b
	jr z, .cancel
	add SCRIPT_REDSHOUSE2F_CHANGE_RED
	ld [wRedsHouse2FCurScript], a
	ld hl, .LetsGoText
	rst _PrintText
	rst TextScriptEnd
.cancel
	call DisableWaitingAfterTextDisplay
	rst TextScriptEnd

.QuestionText:
	text_far _RedsHouse2FWardrobeQuestionText
	text_end

.LetsGoText:
	text_far _RedsHouse2FWardrobeLetsGoText
	text_end

RedsHouse2FWardrobeDoneText:
	text_far _RedsHouse2FWardrobeDoneText
	text_end
