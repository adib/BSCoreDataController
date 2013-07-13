//
//  TimeUtilities.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//

#import "TimeUtilities.h"

void BSSplitTimeInterval(NSTimeInterval time,int* hours,int* minutes,float* seconds)
{
	if (time < 0) {
		// TODO: put some assertion here.
		return;
	}
	int hrs=0,mins=0;
	
	hrs = (int) floor(time / (60 * 60));
	time -= hrs * (60*60);
	
	mins = (int)floor(time/60);
	time -= mins * 60;
	
	//secs = (int) floor(time);
	
	
	if (hours) {
		*hours =  (int) hrs;
	}
	if (minutes) {
		*minutes = (int) mins;
	}
	if (seconds) {
		//*seconds = (int) secs;
        *seconds = (float) time;
	}
}
