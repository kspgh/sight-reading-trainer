//=============================================================================
//  Sight Reading Trainer Plugin
//  
//  Allows to create random notes to train sight reading.
//  Find it at: https://musescore.org/en/project/sight-reading-trainer and 
//  GitHub: https://github.com/kspgh/sight-reading-trainer
//  
//
//  Version: 1.0.6
//	- Corrected the title of the training score from "Site Reading Trainer" to "Sight Reading Trainer"
//
//  Version: 1.0.5
//	- added Element.TIMESIG to indicate that measures are in 4/4
//	- added support <.> notes
//
//
//  Version: 1.0.4
//  - configuration appears as composer. This helps to reproduce a radom score with the same configuration if one saves the score
//
//  Version: 1.0.3
//  - fixed issue: https://musescore.org/en/node/328538
//
//  Version: 1.0.2
//  - fixed another bug with training level control
//  - display the version on top of the dialog
//  - fixed an issue with the last Training level info label
//
//  Version: 1.0.1
//  - Bugfix: https://musescore.org/en/node/328541
//
//  Version: 1.0.0
//  - initial Version
//
//  Todo:
//  - add more levels and structure in a way that complexity raises reasonably
//  - add .-notes 
//  - improve UI for selecting note range
//  - known bug: tempo cannot be changed after training score is created within Musescore by changing the value
//  - add auto transpose into various key's
//  - known bug: Musescore does not create a bass clef when newscore is called with "piano" or "grand-piano"
//
//
//  Copyright (C) 2022 Karsten Spriestersbach
//                Thanks to jeetee for support with tempo changes
//=============================================================================
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

import MuseScore
import FileIO 3.0

MuseScore {
	title: "Sight Reading Trainer"
	menuPath: "Plugins.SightReadingTrainer"
	version: "1.0.6"
	description: qsTr("Creates random notes and rests to train sight reading")
	pluginType: "dialog"
	requiresScore: false
	id: 'pluginId'

	width: 400
	height: 684

function createNoteSet(minNoteInt, maxNoteInt){
		var cMajor = [0, 2, 4, 5, 7, 9, 11];
		var noteSet = [];
		for(var pitch = minNoteInt; pitch < maxNoteInt; pitch++){
			if(!onlyCmajCB.checked || cMajor.indexOf(pitch % 12) >= 0){
				noteSet.push(pitch);
			}
		}
		return noteSet;
	}

	// Ranges are sounding pitches; max is one above the highest note.
	// clef is an index into the clef list. levelShift moves the training
	// levels, which are written around C4, into the voice's range.
	function voiceList(){
		return [
			{ name: "Bass",     clef: 2, min: 40, max: 65, levelShift: -12 }, // E2 - E4
			{ name: "Tenor",    clef: 3, min: 48, max: 70, levelShift: -12 }, // C3 - A4
			{ name: "Alto",     clef: 1, min: 55, max: 77, levelShift: 0 },   // G3 - E5
			{ name: "Soprano",  clef: 1, min: 60, max: 82, levelShift: 0 },   // C4 - A5
			{ name: "Piano",    clef: 0, min: 60, max: 80, levelShift: 0 },   // C4 - G5
			{ name: "Clarinet", clef: 1, min: 52, max: 85, levelShift: 0 },   // E3 - C6
			{ name: "Guitar",   clef: 3, min: 40, max: 77, levelShift: -12 }  // E2 - E5
		];
	}

	function applyVoice(index){
		var v = voiceList()[index];
		resetTrainingLevel();
		scoreType.currentIndex = v.clef;
		minNote.text = "" + v.min;
		maxNote.text = "" + v.max;
	}

	function getFloatFromInput(input)
	{
		var value = input.text;
		if (value == "") {
			  value = input.placeholderText;
		}
		return parseFloat(value);
	}

	function getIntFromInput(input)
	{
		var value = input.text;
		if (value == "") {
			  value = input.placeholderText;
		}
		return parseInt(value);
	}

	function getTempoFromInput(input)
	{
		return getFloatFromInput(input);// / 60;
	}
	
	FileIO {
		id: scoreFile
		onError: function(msg){ console.log(msg) }
	}

	Settings {
		id: settings
		category: "siteReadingTrainer"
		property alias voice: voice.currentIndex
		property alias scoreType: scoreType.currentIndex
		property alias bpmValue: bpmValue.text
		property alias numMeasures: numMeasures.text
		property alias countInCB: countInCB.checked
		property alias showSettingsCB: showSettingsCB.checked
		property alias wholeNoteCB: wholeNoteCB.checked
		property alias halfNoteCB: halfNoteCB.checked
		property alias quarterNoteCB: quarterNoteCB.checked
		property alias eightsNoteCB: eightsNoteCB.checked
		property alias sixteenthNoteCB: sixteenthNoteCB.checked
		property alias maxRestsInput: maxRestsInput.text
		property alias wholeRestCB: wholeRestCB.checked
		property alias halfRestCB: halfRestCB.checked
		property alias quarterRestCB: quarterRestCB.checked
		property alias eightsRestCB: eightsRestCB.checked
		property alias sixteenthRestCB: sixteenthRestCB.checked
		property alias onlyCmajCB: onlyCmajCB.checked
		property alias maxNote: maxNote.text
		property alias minNote: minNote.text
		property alias trainingLevel: trainingLevel.currentIndex
		property alias trainingLevelLabel: trainingLevelLabel.text

	}


    onRun: {
		if ((mscoreMajorVersion == 3) && (mscoreMinorVersion == 0) && (mscoreUpdateVersion < 5)) {
			console.log(qsTr("Unsupported MuseScore version.\nTempoChanges needs v3.0.5 or above.\n"));
            quit();
            return;
		}
	}
	
	function resetToDefaultConfig(){
		bpmValue.text = "50";
		numMeasures.text = "4";
		countInCB.checked = true;
		wholeNoteCB.checked = true;
		halfNoteCB.checked = true;
		quarterNoteCB.checked = true;
		eightsNoteCB.checked = true;
		sixteenthNoteCB.checked = true;
		maxRestsInput.text = "1";
		wholeRestCB.checked = true;
		halfRestCB.checked = true;
		quarterRestCB.checked = true;
		eightsRestCB.checked = true;
		sixteenthRestCB.checked = true;
		onlyCmajCB.checked = true;
		maxNote.text = "73";
		minNote.text = "48";
		trainingLevel.currentIndex = 0;
	}
	
	function resetTrainingLevel(){
		if(0 != trainingLevel.currentIndex){
			trainingLevelLabel.text = "Training Level: Last level: " + (trainingLevel.currentIndex + 1);
		}
		trainingLevel.currentIndex = 0;
	}

	
	function setTrainingLevel(index){
		console.log("setTrainingLevel: " + index);
		var C4 = 60;
		var D4 = 62;
		var E4 = 64;
		var F4 = 65;
		var G4 = 67;
		var A4 = 69;
		var B4 = 71;
		var octave = 12;
		
		if(0 == index){
			
		} else if(1 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+D4;
			minNote.text = ""+C4;

		} else if(2 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+E4;
			minNote.text = ""+C4;

		} else if(3 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+F4;
			minNote.text = ""+C4;

		} else if(4 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+G4;
			minNote.text = ""+C4;

		} else if(5 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+A4;
			minNote.text = ""+C4;

		} else if(6 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+B4;
			minNote.text = ""+C4;

		} else if(7 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+(C4 + octave);
			minNote.text = ""+C4;

		} else if(8 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (D4 + octave);
			minNote.text = "" + C4;

		} else if(9 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (E4 + octave);
			minNote.text = "" + C4;

		} else if(10 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (F4 + octave);
			minNote.text = "" + C4;

		} else if(11 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (G4 + octave);
			minNote.text = "" + C4;

		} else if(12 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (A4 + octave);
			minNote.text = "" + C4;

		} else if(13 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (C4 + octave + octave);
			minNote.text = "" + C4;
		} else if(14 == index){
			//rest training...
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = false;
			halfNoteCB.checked = false;
			quarterNoteCB.checked = true;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "2";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = true;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + D4;
			minNote.text = "" + C4;
		} else if(15 == index){
			//rest training...
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = false;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = true;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = true;
			quarterRestCB.checked = true;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + D4;
			minNote.text = "" + C4;
		} else if(16 == index){
			//rest training...
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = false;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = true;
			eightsNoteCB.checked = true;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = true;
			quarterRestCB.checked = true;
			eightsRestCB.checked = true;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + D4;
			minNote.text = "" + C4;
		} else if(17 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = false;
			// quarterNoteCB.checked = true;
			// eightsNoteCB.checked = false;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = true;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else if(18 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = true;
			// quarterNoteCB.checked = false;
			// eightsNoteCB.checked = false;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = false;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else if(19 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = true;
			// quarterNoteCB.checked = true;
			// eightsNoteCB.checked = true;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = false;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else if(20 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = true;
			// quarterNoteCB.checked = true;
			// eightsNoteCB.checked = true;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = false;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else console.log("Error: Invalid index in Training Level");

		if(0 < index && index <= 16){
			var shift = voiceList()[voice.currentIndex].levelShift;
			minNote.text = "" + (parseInt(minNote.text) + shift);
			maxNote.text = "" + (parseInt(maxNote.text) + shift);
		}
	}

	// Config Info will be written instead of cmposer at the top of the score.
	function createConfigInfo(){
		var str = "bpm: " + bpmValue.text;
		str += "\n measures: " + numMeasures.text; 
		str += "\n countIn: " + countInCB.checked;
		str += "\n WholeNote: " + wholeNoteCB.checked;
		str += "\n halfNote: " + halfNoteCB.checked;
		str += "\n quarterNote: " + quarterNoteCB.checked;
		str += "\n eightsNote: " + eightsNoteCB.checked;
		str += "\n sixteenthNote: " + sixteenthNoteCB.checked;
		str += "\n maxRestsInput: " + maxRestsInput.text;
		str += "\n wholeRest: " + wholeRestCB.checked;
		str += "\n halfRest: " + halfRestCB.checked;
		str += "\n quarterRest: " + quarterRestCB.checked;
		str += "\n eightsRest: " + eightsRestCB.checked;
		str += "\n sixteenthRest: " + sixteenthRestCB.checked;
		str += "\n onlyCmaj: " + onlyCmajCB.checked;
		str += "\n maxNote: " + maxNote.text;
		str += "\n minNote: " + minNote.text;
		return str; 
	}

	//make sure it is always: min_const < min < max < max_const
	function validateMinMaxNote(){
		var maxNoteInt = getIntFromInput(maxNote);
		// console.log("onTextChanged:maxNoteInt: " + maxNoteInt);
		var minNoteInt = getIntFromInput(minNote);
		if(36 > minNoteInt) 
		{
			minNoteInt = 36;
			minNote.text = "" + minNoteInt;
			// console.log("onTextChanged2:minNoteInt: " + minNoteInt);
		}
		if(88 < maxNoteInt) 
		{
			maxNoteInt = 88;
			maxNote.text = "" + maxNoteInt;
			// console.log("onTextChanged2:maxNoteInt: " + maxNoteInt);
		}
		if(minNoteInt >= maxNoteInt){
			minNoteInt = maxNoteInt - 1;
		}
		maxNote.text = "" + maxNoteInt;
		minNote.text = "" + minNoteInt;
	}
	
	// MuseScore 4 cannot open a score made with newScore(), so we write a
	// MusicXML file and open that. Durations are counted in 16th notes.
	// How often each melodic interval should occur, relative to the others.
	// Index 0 is a repeated note, 1 a 2nd, 2 a 3rd ... 7 an octave, 8 anything wider.
	property var intervalWeights: [10, 40, 22, 12, 9, 3, 2, 1.5, 0.5]

	// The same, for notes between the chord notes: nearly always a step.
	property var passingWeights: [6, 75, 12, 4, 2, 0.5, 0.3, 0.2, 0.1]

	// position of a pitch on the staff (C sharp counts as C)
	function staffStep(pitch){
		var steps = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];
		return Math.floor(pitch / 12) * 7 + steps[pitch % 12];
	}

	// Pick an interval size by weight, then one of the notes that far from the
	// previous one. Only interval sizes that fit in the note range are considered.
	function pickPitch(noteSet, previous, weights){
		var chances = weights || intervalWeights;
		if(undefined === previous){
			return noteSet[Math.floor(Math.random() * noteSet.length)];
		}
		var groups = {};
		for(var i = 0; i < noteSet.length; i++){
			var size = Math.min(Math.abs(staffStep(noteSet[i]) - staffStep(previous)), 8);
			if(!groups[size]) groups[size] = [];
			groups[size].push(noteSet[i]);
		}
		var sizes = Object.keys(groups);
		var total = 0;
		for(var j = 0; j < sizes.length; j++) total += chances[sizes[j]];
		var r = Math.random() * total;
		var k = 0;
		while(k < sizes.length - 1 && r >= chances[sizes[k]]){
			r -= chances[sizes[k]];
			k++;
		}
		var notes = groups[sizes[k]];
		return notes[Math.floor(Math.random() * notes.length)];
	}

	// melody remembers the previous pitch of one staff across measures
	function randomMeasure(noteSet, melody){
		var durations = [
			{ len: 16, note: wholeNoteCB.checked,     rest: wholeRestCB.checked },
			{ len: 8,  note: halfNoteCB.checked,      rest: halfRestCB.checked },
			{ len: 4,  note: quarterNoteCB.checked,   rest: quarterRestCB.checked },
			{ len: 2,  note: eightsNoteCB.checked,    rest: eightsRestCB.checked },
			{ len: 1,  note: sixteenthNoteCB.checked, rest: sixteenthRestCB.checked }
		];
		var maxRests = getFloatFromInput(maxRestsInput);
		var remaining = 16;
		var rests = 0;
		var lastWasRest = false;
		var events = [];
		while(0 < remaining){
			// no two rests in a row, and at most maxRests per measure
			var restOk = !lastWasRest && rests < maxRests;
			var choices = [];
			for(var i = 0; i < durations.length; i++){
				var d = durations[i];
				if(d.len > remaining) continue;
				if(d.note) choices.push({ len: d.len, rest: false });
				if(d.rest && restOk) choices.push({ len: d.len, rest: true });
			}
			if(0 == choices.length){
				// nothing selected fits: fill the rest of the measure with rests
				for(var f = 16; f >= 1; f /= 2){
					if(f <= remaining){
						events.push({ len: f, rest: true });
						remaining -= f;
					}
				}
				break;
			}
			var event = choices[Math.floor(Math.random() * choices.length)];
			if(!event.rest) event.pitch = melody.pitch = pickPitch(noteSet, melody.pitch);
			else rests++;
			lastWasRest = event.rest;
			remaining -= event.len;
			events.push(event);
		}
		return events;
	}

	// ---- Structured music (used when "Only Cmaj" is ticked) ----
	// 4-bar phrases in question/answer pairs over a chord progression, with
	// rhythms built from cells that line up with the beat.

	// Chords are scale degrees: 0 = C, 1 = Dm, 3 = F, 4 = G, 5 = Am.
	// A question ends away from C; its answer repeats the first two bars
	// and closes G - C.
	function planChords(measures){
		var questions = [[0, 3, 0, 4], [0, 5, 3, 4], [0, 4, 5, 3], [0, 3, 1, 4]];
		var chords = [];
		var question;
		for(var i = 0; i < measures; i++){
			var bar = i % 4;
			if(0 == i % 8) question = questions[Math.floor(Math.random() * questions.length)];
			var answering = (i % 8) >= 4;
			chords.push(answering ? [question[0], question[1], 4, 0][bar] : question[bar]);
		}
		// finish with a cadence
		chords[measures - 1] = 0;
		if(1 < measures) chords[measures - 2] = (chords[measures - 2] == 0) ? 4 : chords[measures - 2];
		return chords;
	}

	// Rhythm patterns in 16ths; a negative number is a rest.
	function rhythmCells(){
		var whole = wholeNoteCB.checked, half = halfNoteCB.checked, quarter = quarterNoteCB.checked;
		var eighth = eightsNoteCB.checked, sixteenth = sixteenthNoteCB.checked;
		var cells = [
			{ use: whole,                  weight: 1, parts: [16] },
			{ use: wholeRestCB.checked,    weight: 0.3, parts: [-16] },
			{ use: half,                   weight: 3, parts: [8] },
			{ use: halfRestCB.checked,     weight: 0.5, parts: [-8] },
			{ use: quarter && eighth,      weight: 2, parts: [6, 2] },
			{ use: quarter,                weight: 5, parts: [4] },
			{ use: quarterRestCB.checked,  weight: 1, parts: [-4] },
			{ use: eighth,                 weight: 4, parts: [2, 2] },
			{ use: eightsRestCB.checked && eighth,       weight: 0.5, parts: [-2, 2] },
			{ use: sixteenth,              weight: 1, parts: [1, 1, 1, 1] },
			{ use: eighth && sixteenth,    weight: 1, parts: [2, 1, 1] },
			{ use: eighth && sixteenth,    weight: 1, parts: [1, 1, 2] },
			{ use: sixteenthRestCB.checked && sixteenth, weight: 0.3, parts: [-1, 1, 1, 1] }
		];
		return cells.filter(function(cell){ return cell.use; });
	}

	function cellLength(cell){
		return cell.parts.reduce(function(sum, part){ return sum + Math.abs(part); }, 0);
	}

	// Fill a bar from the start up to "until" (in 16ths).
	function fillBar(until){
		var cells = rhythmCells();
		var maxRests = getFloatFromInput(maxRestsInput);
		var events = [];
		var pos = 0;
		var rests = 0;
		while(pos < until){
			var lastWasRest = 0 < events.length && events[events.length - 1].rest;
			var choices = cells.filter(function(cell){
				var len = cellLength(cell);
				// whole bar cells start the bar, half bar cells start on beat 1 or 3
				if(pos + len > until || (16 == len && 0 != pos) || (8 == len && 0 != pos % 8)) return false;
				var count = cell.parts.filter(function(part){ return part < 0; }).length;
				if(0 < count && (rests + count > maxRests || (lastWasRest && cell.parts[0] < 0))) return false;
				return true;
			});
			if(0 == choices.length){
				// nothing selected fits: fill with a rest
				var f = 16;
				while(f > until - pos || 0 != pos % f) f /= 2;
				events.push({ len: f, rest: true });
				pos += f;
				continue;
			}
			var total = choices.reduce(function(sum, cell){ return sum + cell.weight; }, 0);
			var r = Math.random() * total;
			var k = 0;
			while(k < choices.length - 1 && r >= choices[k].weight){
				r -= choices[k].weight;
				k++;
			}
			choices[k].parts.forEach(function(part){
				events.push({ len: Math.abs(part), rest: part < 0 });
				if(part < 0) rests++;
				pos += Math.abs(part);
			});
		}
		return events;
	}

	// The last bar of a phrase settles on a long note where the settings allow.
	function phraseEndRhythm(){
		if(wholeNoteCB.checked && (!halfNoteCB.checked || Math.random() < 0.4)){
			return [{ len: 16, rest: false }];
		}
		if(halfNoteCB.checked){
			return fillBar(8).concat([{ len: 8, rest: false }]);
		}
		var events = fillBar(16);
		for(var tries = 0; tries < 30 && events[events.length - 1].rest; tries++){
			events = fillBar(16);
		}
		return events;
	}

	function chordNotes(noteSet, chord){
		var scale = [0, 2, 4, 5, 7, 9, 11];
		var tones = [scale[chord], scale[(chord + 2) % 7], scale[(chord + 4) % 7]];
		return noteSet.filter(function(pitch){ return tones.indexOf(pitch % 12) >= 0; });
	}

	// The closing note: the nearest C, or for a question the nearest chord note other than C.
	function cadenceNote(noteSet, chord, home, previous){
		var notes = home ? noteSet.filter(function(pitch){ return 0 == pitch % 12; })
		                 : chordNotes(noteSet, chord).filter(function(pitch){ return 0 != pitch % 12; });
		if(0 == notes.length) notes = chordNotes(noteSet, chord);
		if(0 == notes.length) notes = noteSet;
		if(undefined === previous) return notes[0];
		return notes.reduce(function(best, pitch){
			return Math.abs(pitch - previous) < Math.abs(best - previous) ? pitch : best;
		});
	}

	// Chord notes on beats 1 and 3, mostly steps in between.
	function addPitches(rhythm, noteSet, chord, ending, melody){
		var last = -1;
		for(var i = 0; i < rhythm.length; i++){
			if(!rhythm[i].rest) last = i;
		}
		var pos = 0;
		return rhythm.map(function(part, i){
			var event = { len: part.len, rest: part.rest };
			var strong = 0 == pos % 8;
			pos += part.len;
			if(event.rest) return event;
			if(ending && i == last){
				event.pitch = cadenceNote(noteSet, chord, "home" == ending, melody.pitch);
			}else{
				var tones = chordNotes(noteSet, chord);
				event.pitch = (strong && 0 < tones.length) ? pickPitch(tones, melody.pitch)
				                                          : pickPitch(noteSet, melody.pitch, passingWeights);
			}
			melody.pitch = event.pitch;
			return event;
		});
	}

	// All the bars for one staff.
	function composeStaff(noteSet, chords){
		var bars = [];
		var rhythms = [];
		var melody = {};
		for(var i = 0; i < chords.length; i++){
			var bar = i % 4;
			var finalBar = i == chords.length - 1;
			var answering = (i % 8) >= 4;
			if(answering && bar < 2 && !finalBar){
				// the answer starts the way its question did
				rhythms.push(rhythms[i - 4]);
				bars.push(bars[i - 4]);
				for(var e = 0; e < bars[i].length; e++){
					if(!bars[i][e].rest) melody.pitch = bars[i][e].pitch;
				}
				continue;
			}
			var ending = (finalBar || (answering && 3 == bar)) ? "home" : (3 == bar ? "open" : "");
			var rhythm;
			if(ending) rhythm = phraseEndRhythm();
			else if(2 == bar && Math.random() < 0.5) rhythm = rhythms[i - 2];
			else rhythm = fillBar(16);
			rhythms.push(rhythm);
			bars.push(addPitches(rhythm, noteSet, chords[i], ending, melody));
		}
		return bars;
	}

	function escapeXml(text){
		return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
	}

	function noteXml(event, staff){
		var types = { 16: "whole", 8: "half", 6: "quarter", 4: "quarter", 2: "eighth", 1: "16th" };
		var xml = "<note>";
		if(event.rest){
			xml += (16 == event.len) ? '<rest measure="yes"/>' : "<rest/>";
		}else{
			var steps  = ["C","C","D","D","E","F","F","G","G","A","A","B"];
			var alters = [ 0,  1,  0,  1,  0,  0,  1,  0,  1,  0,  1,  0 ];
			var pc = event.pitch % 12;
			xml += "<pitch><step>" + steps[pc] + "</step>";
			if(alters[pc]) xml += "<alter>1</alter>";
			xml += "<octave>" + (Math.floor(event.pitch / 12) - 1) + "</octave></pitch>";
		}
		xml += "<duration>" + event.len + "</duration><voice>" + (staff * 4 - 3) + "</voice>";
		xml += "<type>" + types[event.len] + "</type>" + (6 == event.len ? "<dot/>" : "") + "<staff>" + staff + "</staff></note>\n";
		return xml;
	}

	// layout: 0 = piano (both clefs), 1 = treble, 2 = bass, 3 = treble 8vb.
	// Piano's lower staff uses the selected note range one octave lower.
	function createMusicXml(title, layout, noteSet, measures, countIn, tempo){
		var lower = noteSet.map(function(pitch){ return pitch - 12; });
		var staves = (0 == layout) ? [noteSet, lower] : [noteSet];
		var clefs  = [["G", "F"], ["G"], ["F"], ["G"]][layout];

		var xml = '<?xml version="1.0" encoding="UTF-8"?>\n<score-partwise version="4.0">\n';
		xml += "<work><work-title>" + escapeXml(title) + "</work-title></work>\n";
		if(showSettingsCB.checked){
			xml += '<identification><creator type="composer">' + escapeXml(createConfigInfo()) + "</creator></identification>\n";
		}
		xml += '<part-list><score-part id="P1"><part-name>Piano</part-name>';
		xml += '<score-instrument id="P1-I1"><instrument-name>Piano</instrument-name></score-instrument>';
		xml += '<midi-instrument id="P1-I1"><midi-program>1</midi-program></midi-instrument></score-part></part-list>\n';
		xml += '<part id="P1">\n';

		var melodies = [{}, {}];
		var music = null;
		if(onlyCmajCB.checked){
			var chords = planChords(measures);
			music = staves.map(function(set){ return composeStaff(set, chords); });
		}
		var total = countIn ? measures + 1 : measures;
		for(var m = 0; m < total; m++){
			xml += '<measure number="' + (m + 1) + '">\n';
			if(0 == m){
				xml += "<attributes><divisions>4</divisions><key><fifths>0</fifths></key>";
				xml += "<time><beats>4</beats><beat-type>4</beat-type></time>";
				xml += "<staves>" + staves.length + "</staves>";
				for(var c = 0; c < clefs.length; c++){
					xml += '<clef number="' + (c + 1) + '"><sign>' + clefs[c] + "</sign><line>" + ("G" == clefs[c] ? 2 : 4) + "</line>" + (3 == layout ? "<clef-octave-change>-1</clef-octave-change>" : "") + "</clef>";
				}
				xml += "</attributes>\n";
				xml += '<direction placement="above"><direction-type><metronome><beat-unit>quarter</beat-unit>';
				xml += "<per-minute>" + tempo + "</per-minute></metronome></direction-type>";
				xml += '<staff>1</staff><sound tempo="' + tempo + '"/></direction>\n';
			}
			for(var s = 0; s < staves.length; s++){
				if(0 < s) xml += "<backup><duration>16</duration></backup>\n";
				var events = (countIn && 0 == m) ? [{ len: 16, rest: true }] : music ? music[s][countIn ? m - 1 : m]
				           : randomMeasure(staves[s], melodies[s]);
				for(var e = 0; e < events.length; e++){
					xml += noteXml(events[e], s + 1);
				}
			}
			xml += "</measure>\n";
		}
		return xml + "</part>\n</score-partwise>\n";
	}

	// first unused "Sight Reading <voice> <n>" in the MuseScore scores folder
	function nextScoreName(folder, voiceName){
		var base = "Sight Reading " + voiceName + " ";
		for(var n = 1; ; n++){
			var used = [".musicxml", ".mscz"].some(function(ext){
				scoreFile.source = folder + base + n + ext;
				return scoreFile.exists();
			});
			if(!used) return base + n;
		}
	}

	function applySiteReadingTrainer(){
		var tempo = getTempoFromInput(bpmValue);
		var measures = getIntFromInput(numMeasures);

		validateMinMaxNote();
		var minNoteInt = getIntFromInput(minNote);
		var noteSet = createNoteSet(minNoteInt, getIntFromInput(maxNote));
		if(0 == noteSet.length) noteSet = [minNoteInt];

		var folder = scoreFile.homePath() + "/Documents/MuseScore4/Scores/";
		var layout = scoreType.currentIndex;
		var title = nextScoreName(folder, voiceList()[voice.currentIndex].name);
		var xml = createMusicXml(title, layout, noteSet, measures, countInCB.checked, tempo);

		var path = folder + title + ".musicxml";
		scoreFile.source = path;
		if(!scoreFile.write(xml)){
			statusLabel.text = "Could not write " + path;
			return false;
		}
		if(!readScore(path)){
			statusLabel.text = "Saved, but could not open " + path;
			return false;
		}
		return true;
	}

	GridLayout {
            id: 'mainLayout'
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            rowSpacing: 2
            columnSpacing: 8
            columns: 2
			rows: 21
            focus: true
			
            // Canvas {
                  // id: canvas
                  //Layout.rowSpan: 2
                  // Layout.minimumWidth: 102
                  // Layout.minimumHeight: 102
                  // Layout.fillWidth: true
                  // Layout.fillHeight: true
                  
                  // onPaint: {
                        // var w = canvas.width;
                        // var h = canvas.height;

						// console.log("bpmValue: " + bpmValue);
						// console.log("getFloatFromInput(bpmValue): " + getFloatFromInput(bpmValue));
                        // canvasBPM.text = getFloatFromInput(bpmValue);
                        // canvasNumMeasures.text = getFloatFromInput(numMeasures);

						// console.log("onPaint");

						// var maxNoteInt = getIntFromInput(maxNote);
						// console.log("onPaint1:maxNoteInt: " + maxNoteInt);
						// var minNoteInt = getIntFromInput(minNote);
						// console.log("onPaint1:minNoteInt: " + minNoteInt);
						// if(0 > minNoteInt) 
						// {
							// minNoteInt = 0;
							// minNote.text = "" + minNoteInt;
							// console.log("onPaint2:minNoteInt: " + minNoteInt);
						// }
						// if(1 > maxNoteInt) 
						// {
							// maxNoteInt = 1;
							// maxNote.text = "" + maxNoteInt;
							// console.log("onPaint2:maxNoteInt: " + maxNoteInt);
						// }
						// if(minNoteInt > maxNoteInt){
							// minNoteInt = maxNoteInt - 1;
						// }
                  // }
				  
                  // Label {
                        // id: canvasBPM
                        // color: '#d8d8d8'
                  // }
                  // Label {
                        // id: canvasNumMeasures
                        // color: '#d8d8d8'
                  // }
				  
            // } //end of Canvas

            Label {
                  text: qsTr("Version: " + version)
				  Layout.columnSpan: 2
            }
            Label {
                  text: qsTr("BPM:")
            }
            TextField {
                id: bpmValue
                placeholderText: '50'
                validator: DoubleValidator { bottom: 1;/* top: 512;*/ decimals: 1; notation: DoubleValidator.StandardNotation; }
                implicitHeight: 24
                topPadding: 2; bottomPadding: 2
                // onTextChanged: { 
					// //canvas.requestPaint(); 
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, bpmValue");
					resetTrainingLevel();
				}
				onPressed: {
					console.log("onPressed, bpmValue");
					resetTrainingLevel();
				}

				  
            }
            Label {
                  text: qsTr("Num Measures:")
            }
            TextField {
                id: numMeasures
                placeholderText: '16'
                validator: DoubleValidator { bottom: 1;/* top: 512;*/ decimals: 1; notation: DoubleValidator.StandardNotation; }
                implicitHeight: 24
                topPadding: 2; bottomPadding: 2
                // onTextChanged: { 
					// //canvas.requestPaint(); 
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, numMeasures");
					resetTrainingLevel();
				}
				onPressed: {
					console.log("onPressed, numMeasures");
					resetTrainingLevel();
				}

            }
			
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: showSettingsCB
				text: "Show settings on score"
				Layout.columnSpan: 2
				checked: true
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: countInCB
				text: "Add count in measure"
				Layout.columnSpan: 2
				checked: true
				//exclusiveGroup: exclusiveGroup
				onClicked: { 
					//console.log("onClicked: countInCB"); 
					resetTrainingLevel();
				}
			}
			
            Label {
                  text: qsTr("Notes:")
				  Layout.columnSpan: 2
            }
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: wholeNoteCB
				text: "whole"
				checked: true
				onClicked: { 
					//console.log("onClicked: wholeNoteCB"); 
					resetTrainingLevel();
				}
			}
			// ComboBox {
				// id: wholeNoteComb
				// //Layout.columnSpan: 2
				// currentIndex: 0
				// width: parent.width
				// //implicitHeight: 50
				// implicitWidth: 380
				// model: ["--whole--",
				// "whole", 
				// "whole + ."]
				// onCurrentIndexChanged: {
					// //trainingLevelLabel.text = "Training Level: Last level: " + (currentIndex+1)
					// resetTrainingLevel();
				// }
			// }
			
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: halfNoteCB
				text: "half"
				checked: true
				onClicked: { 
					//console.log("onClicked: halfNoteCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: quarterNoteCB
				text: "quarter"
				checked: true
				onClicked: { 
					//console.log("onClicked: quarterNoteCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: eightsNoteCB
				text: "eights"
				checked: true
				onClicked: { 
					//console.log("onClicked: eightsNoteCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: sixteenthNoteCB
				text: "sixteenth"
				checked: true
				onClicked: { 
					//console.log("onClicked: sixteenthNoteCB"); 
					resetTrainingLevel();
				}
			}
			// CheckBox {
				// id: dotNoteCB
				// text: "'.'(dot) notes"
				// checked: true
				// onClicked: { 
					// //console.log("onClicked: sixteenthRestCB"); 
					// resetTrainingLevel();
				// }
			// }

		
            Label {
                  text: qsTr("Rests:")
				  Layout.columnSpan: 2
            }
			Label {
                  text: qsTr("Max Rests per Measure:")
            }
            TextField {
                id: maxRestsInput
                placeholderText: '1'
                validator: DoubleValidator { bottom: 1;/* top: 512;*/ decimals: 1; notation: DoubleValidator.StandardNotation; }
                implicitHeight: 24
                topPadding: 2; bottomPadding: 2
                //onTextChanged: { canvas.requestPaint(); }
				onEditingFinished: {
					// console.log("onEditingFinished, maxRestsInput");
					resetTrainingLevel();
				}
				onPressed: {
					console.log("onPressed, maxRestsInput");
					resetTrainingLevel();
				}
				
            }
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: wholeRestCB
				text: "whole"
				checked: true
				onClicked: { 
					//console.log("onClicked: wholeRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: halfRestCB
				text: "half"
				checked: true
				onClicked: { 
					//console.log("onClicked: halfRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: quarterRestCB
				text: "quarter"
				checked: true
				onClicked: { 
					//console.log("onClicked: quarterRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: eightsRestCB
				text: "eights"
				checked: true
				onClicked: { 
					//console.log("onClicked: eightsRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: sixteenthRestCB
				text: "sixteenth"
				checked: true
				onClicked: { 
					//console.log("onClicked: sixteenthRestCB"); 
					resetTrainingLevel();
				}
			}
			// CheckBox {
				// id: dotRestCB
				// text: "'.'(dot) rests"
				// checked: true
				// onClicked: { 
					// //console.log("onClicked: sixteenthRestCB"); 
					// resetTrainingLevel();
				// }
			// }
 
			// CheckBox {
				// id: augmentedDot
				// text: "dot <.>"
				// checked: true
				// //exclusiveGroup: exclusiveGroup
				// onClicked: { 
					//console.log("onClicked: sixteenthRestCB"); 
					// resetTrainingLevel();
				// }
			// }
			
			Label {
                  text: qsTr("Random Notes Set:")
				  Layout.columnSpan: 2
            }
			Label {
                  text: qsTr("(Note: min <= max!!, 35 < min < max < 89)")
				  Layout.columnSpan: 2
            }

			Label {
				text: qsTr("Voice / Instrument:")
			}
			ComboBox {
				Layout.preferredHeight: 24; topPadding: 0; bottomPadding: 0
				id: voice
				currentIndex: 4
				model: ["Bass", "Tenor", "Alto", "Soprano", "Piano", "Clarinet", "Guitar"]
				onActivated: applyVoice(currentIndex)
			}
			Label {
				text: qsTr("Clef:")
			}
			ComboBox {
				Layout.preferredHeight: 24; topPadding: 0; bottomPadding: 0
				id: scoreType
				implicitWidth: 180
				model: ["Piano (both clefs)", "Treble", "Bass", "Treble 8vb"]
			}

			CheckBox {
				Layout.preferredHeight: 22; padding: 0
				id: onlyCmajCB
				text: "Only Cmaj"
				Layout.columnSpan: 2
				checked: true
				//exclusiveGroup: exclusiveGroup
				onClicked: { 
					//console.log("onClicked: onlyCmajCB"); 
					resetTrainingLevel();
				}
			}

			Label {
                  text: qsTr("Max Note (C5=73):")
            }
            TextField {
				id: maxNote
				placeholderText: '72'
				validator: IntValidator { bottom: 37; top: 88;}
				implicitHeight: 24
                topPadding: 2; bottomPadding: 2
				//                  onTextChanged: { canvas.requestPaint(); }
				// onTextChanged: { 
					// console.log("onTextChanged: maxNote");
					// resetTrainingLevel();
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, maxNote");
					//resetTrainingLevel();
					validateMinMaxNote();
				}
				onPressed: {
					console.log("onPressed, maxNote");
					resetTrainingLevel();
				}
            }

			Label {
                  text: qsTr("Min Note(C3=48):")
            }
            TextField {
				id: minNote
				placeholderText: '48'
				validator: IntValidator { bottom: 36; top: 87;}
				implicitHeight: 24
                topPadding: 2; bottomPadding: 2
				// onTextChanged: { 
					// console.log("onTextChanged: minNote");
					// resetTrainingLevel();
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, minNote");
					//resetTrainingLevel();
					validateMinMaxNote();
				}
				onPressed: {
					console.log("onPressed, minNote");
					resetTrainingLevel();
				}
            }
			
			Label {
                  id: trainingLevelLabel
				  text: qsTr("Training Level: ")
				  Layout.columnSpan: 2
            }
			
			ComboBox {
				Layout.preferredHeight: 24; topPadding: 0; bottomPadding: 0
				id: trainingLevel
				Layout.columnSpan: 2
				currentIndex: 0
				width: parent.width
				//implicitHeight: 50
				implicitWidth: 380
				model: ["1: user defined",
				"2: just C4, whole + half note", 
				"3: C4, D4, whole + half note", 
				"4: C4 - E4, whole + half note", 
				"5: C4 - F4, whole + half note", 
				"6: C4 - G4, whole + half note", 
				"7: C4 - A4, whole + half note", 
				"8: C4 - B4, whole + half note", 
				"9: C4 - C5, whole + half note", 
				"10: C4 - D5, whole + half note", 
				"11: C4 - E5, whole + half note", 
				"12: C4 - F5, whole + half note", 
				"13: C4 - G5, whole + half note", 
				"14: C4 - A5, whole + half note", 
				"15: C4, 4th note, 4th rest", 
				"16: C4, half/4th note, half/4th rest", 
				"17: C4, half/4th/8th note, half/4th/8th rest", 
				"18: undefined", 
				"19: undefined", 
				"20: undefined"]
				onCurrentIndexChanged: {
					//trainingLevelLabel.text = "Training Level: Last level: " + (currentIndex+1)
					setTrainingLevel(currentIndex);
				}
			}
			
            // Button {
                  // id: resetButton
                  // Layout.columnSpan: 2
                  // text: qsTranslate("PrefsDialogBase", "Reset to Default")
                  // onClicked: {
                        // resetTrainingLevel();
						// resetToDefaultConfig();
                  // }
            // }
			Label {
				id: statusLabel
				visible: text != ""
				Layout.columnSpan: 2
				Layout.maximumWidth: 380
				wrapMode: Text.WordWrap
				color: "red"
			}
            Button {
            	Layout.preferredHeight: 26; topPadding: 2; bottomPadding: 2
                  id: applyButton
                  //Layout.columnSpan: 2
                  text: qsTranslate("PrefsDialogBase", "Create Training Sheet")
                  onClicked: {
                        if(applySiteReadingTrainer()) quit();
                  }
            }
            Button {
            	Layout.preferredHeight: 26; topPadding: 2; bottomPadding: 2
                  id: cancelButton
                  //Layout.columnSpan: 2
                  text: qsTranslate("PrefsDialogBase", "Exit")
                  onClicked: {
                        quit();
                  }
            }
      }

      Keys.onEscapePressed: {
            quit();
      }
      Keys.onReturnPressed: {
            if(applySiteReadingTrainer()) quit();
      }
      Keys.onEnterPressed: {
            if(applySiteReadingTrainer()) quit();
      }
	  // Keys.onPressed: {
		// console.log("event.key: " + event.key);
        // if (event.key == Qt.Key_Left) {
            // console.log("move left");
            // event.accepted = true;
        // }
	  // }
}
