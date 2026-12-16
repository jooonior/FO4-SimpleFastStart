ScriptName SimpleFastStart extends Quest

int[] Property StagesToSet auto mandatory
{MQ101 stages to set during fast start. Order doesn't matter, lower stages are always set before higher ones.}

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
	; Using insert sort because it's fast on already sorted arrays.
	InsertSort(StagesToSet)
	SetMQ101Stages(StagesToSet)
	CompleteMiscPreWarQuests()
EndFunction

Function InsertSort(int[] A)
	int i = 1
	while (i < A.Length)
		int x = A[i]
		int j = i
		while (j > 0 && A[j-1] > x)
			A[j] = A[j-1]
			j -= 1
		endwhile
		A[j] = x
		i += 1
	endwhile
EndFunction

Function SetMQ101Stages(int[] aiStages)
	int i = 0
	while (i < aiStages.Length)
		int stage = aiStages[i]
		if (MQ101.GetStage() < stage && !MQ101.IsStageDone(stage))
			; Works because `SetStage` waits for attached fragments to finish.
			if (!MQ101.SetStage(stage))
				Debug.TraceAndBox("Can't set MQ101 stage to " + stage, 2)
			endif
		endif
		i += 1
	endwhile
EndFunction

Function CompleteMiscPreWarQuests()
	MQ101PlayerComments.SetStage(1000)
	MQ101Radio.SetStage(100)
	MQ101SanctuaryHills.SetStage(1000)
	; Setting MQ101TVStation stage to 200 causes Player to get stuck in cryopod.
	MQ101TVStation.Stop()
	MQ101Vault111.SetStage(1000)
EndFunction
