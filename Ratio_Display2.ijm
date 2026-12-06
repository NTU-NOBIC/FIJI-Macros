//a macro to display a pseudocolour ratiometric image of ration of intensities in 2 channels of an image
//pseudocolour represents ratio, intensity scales as the sum of the two channels
//by Radek Machan, NOBIC, NTU, https://www.nobic.sg/index.html

macro "RatioDisplay"{
	getDimensions(width, height, channels, slices, frames);
	Orig = getImageID();
	BaseA = 0;
	BaseB = 0;
	CorrectChan = false; //Check whether channles have been selected correctly (not larger than number of channels in the image
	//user settings dialogue
	Dialog.create("Settings");
	Dialog.addMessage("select channels to display ratio A/B");
	Dialog.addNumber("number of channel A:",1); //select 1st channel 
	Dialog.addNumber("number of channel B:",2); //select 2nd channel
	Dialog.addCheckbox("Subtract Baselines", false);
	Dialog.addMessage("an ROI to determine baselines will have to be selected");
	Dialog.show();

	if (channels < 2) {
		Dialog.addMessage("At least 2 channels needed");
		Dialog.show();
	} else {

		while (!CorrectChan) {
			ChanA = Dialog.getNumber;	
			ChanB = Dialog.getNumber;
			baseline = Dialog.getCheckbox();
	
			if (ChanA > channels || ChanB > channels) {
				Dialog.addMessage("Wrongly selected channel, larger than number of channels");
				Dialog.show();
			} else CorrectChan = true;
		}
			
		if (CorrectChan) {
			
			//get and subtract baseline
			if (baseline){
				waitForUser("Select ROI for baseline");
				if (selectionType() < 0) Dialog.addMessage("A selection for baseline is needed"); 
				else {
					Stack.setChannel(ChanA);
					getStatistics(area, BaseA, min, max, std, histogram);
					Stack.setChannel(ChanB);
					getStatistics(area, BaseB, min, max, std, histogram);
					run("Select None");
				}
			}
			
			setBatchMode("hide");
			
			selectImage(Orig);
			Stack.setChannel(ChanA);
			run("Duplicate...", " ");
			run("Subtract...", "value="+BaseA);
			ImA = getImageID();
			selectImage(Orig);
			Stack.setChannel(ChanB);
			run("Duplicate...", " ");
			run("Subtract...", "value="+BaseB);
			ImB = getImageID();
			
			imageCalculator("Divide create 32-bit", ImA, ImB);
			rename("Ratio");
			run("Spectrum");
			run("Duplicate...", " ");
			run("RGB Color");
			Ratio = getImageID();		
			
			imageCalculator("Add create 32-bit", ImA, ImB);
			Int = getImageID();
			getStatistics(area, mean, min, max, std, histogram);
			norm = (max - min);
			run("Subtract...", "value="+min);
			run("Divide...", "value="+norm);
			run("Multiply...", "value=100");
			
			selectImage(Ratio);
			run("RGB to CIELAB");
			DLAB = getImageID();
			run("Duplicate...", "use");
			DL = getImageID();
			imageCalculator("Subtract 32-bit", DLAB,DL);
			imageCalculator("Add 32-bit", DLAB,Int);
			selectImage(DLAB);
			run("RGB to CIELAB");
			rename("Display");
			
			selectImage(ImA);
			close();
			selectImage(ImB);
			close();
			selectImage(Int);
			close();
			selectImage(Ratio);
			close();
			selectImage(DLAB);
			close();
			selectImage(DL);
			close();
			
			setBatchMode("exit and display");
		}
}
