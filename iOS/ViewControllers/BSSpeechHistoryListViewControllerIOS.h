//
//  BSSpeechHistoryListViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>

// ---
@class BSSpeechHistoryLogic;
// ---

@interface BSSpeechHistoryListViewControllerIOS : UITableViewController


@property (nonatomic,weak) BSSpeechHistoryLogic* speechHistoryLogic;

@end

