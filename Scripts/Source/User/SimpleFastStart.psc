ScriptName SimpleFastStart extends Quest

Quest Property MQ101 auto const mandatory
Quest Property MQ101PlayerComments auto const mandatory
Quest Property MQ101Radio auto const mandatory
Quest Property MQ101SanctuaryHills auto const mandatory
Quest Property MQ101TVStation auto const mandatory
Quest Property MQ101Vault111 auto const mandatory

ReferenceAlias Property CoffeeCup auto const mandatory
Message Property SkipPrompt auto const mandatory

int SkipPrompt_YES = 0 const
int SkipPrompt_NO = 1 const
int SkipPrompt_LATER = 2 const

; Stage 30 is when Player first walks into kitchen and is greeted by Codsworth.
int FastStartMQ101Stage = 30 const

Event OnQuestInit()
	; Stop if not a new game.
	if (MQ101.IsCompleted() || MQ101.GetStage() >= FastStartMQ101Stage)
		Stop()
		return
	endif

	RegisterForRemoteEvent(MQ101, "OnQuestShutdown")
	RegisterForRemoteEvent(MQ101, "OnStageSet")
EndEvent

Event Quest.OnQuestShutdown(Quest akSender)
	; Stop when MQ101 shuts down.
	Stop()
EndEvent

Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	if (auiStageID >= FastStartMQ101Stage)
		UnregisterForRemoteEvent(MQ101, "OnStageSet")
		; Don't block stage from finishing.
		CallFunctionNoWait("AskFastStart", new Var[0])
	endif
EndEvent

Function AskFastStart()
	int response = GetFastStartChoiceSetting()
	if (response < 0)
		response = GetFastStartChoicePrompt()
	endif

	if (response == SkipPrompt_YES)
		RunFastStart()
	elseif (response == SkipPrompt_NO)
		Stop()
	elseif (response == SkipPrompt_LATER)
		RegisterForRemoteEvent(CoffeeCup, "OnActivate")
	else
		Debug.TraceAndBox("Invalid response " + response, 2)
	endif
EndFunction

int Function GetFastStartChoiceSetting()
	; Get setting if MCM is available but don't depend on it.
	Var[] args = new Var[2]
	args[0] = "SimpleFastStart"
	args[1] = "iFastStartChoice:Main"
	Var setting = Utility.CallGlobalFunction("MCM", "GetModSettingInt", args)
	if (setting is int)
		; Values are shifted by one because the first option is "ask".
		return (setting as int) - 1
	endif
	return -1
EndFunction

int Function GetFastStartChoicePrompt()
	; Set stage if CoffeeCup is missing to hide SkipPrompt button.
	; Because I couldn't get message condition to run on quest alias.
	ObjectReference CoffeeCupRef = CoffeeCup.GetRef()
	if (CoffeeCupRef == None || CoffeeCupRef.IsDisabled())
		SetStage(10)
	endif

	return SkipPrompt.Show()
EndFunction

Event ReferenceAlias.OnActivate(ReferenceAlias akSender, ObjectReference akActionRef)
	RunFastStart()
EndEvent

Function RunFastStart()
	RegisterForMenuOpenCloseEvent("SPECIALMenu")
	Game.ShowSPECIALMenu()
EndFunction

Event OnMenuOpenCloseEvent(String asMenuName, Bool abOpening)
	if (!abOpening)
		UnregisterForMenuOpenCloseEvent("SPECIALMenu")
		CompletePreWarSequence()
	endif
EndEvent

Function CompletePreWarSequence()
	Game.FadeOutGame(true, true, 0.0, 1.0, true)
	; Stage 400 is when house door opens. Can't be skipped because it runs important code.
	TrySetMQ101Stage(400)
	; Stage 405 disables sound category for pre-war house interior.
	TrySetMQ101Stage(405)
	; Stage 900 is when Player is teleported into post-war cryopod.
	MQ101.SetStage(900)
	CompleteMiscPreWarQuests()
EndFunction

Function TrySetMQ101Stage(int aiStage)
	if (!MQ101.IsStageDone(aiStage) && MQ101.GetStage() < aiStage)
		MQ101.SetStage(aiStage)
	endif
EndFunction

Function CompleteMiscPreWarQuests()
	MQ101PlayerComments.SetStage(1000)
	MQ101Radio.SetStage(100)
	MQ101SanctuaryHills.SetStage(1000)
	; Setting MQ101TVStation stage to 200 causes Player to get stuck in cryopod.
	MQ101TVStation.Stop()
	MQ101Vault111.SetStage(1000)
EndFunction
