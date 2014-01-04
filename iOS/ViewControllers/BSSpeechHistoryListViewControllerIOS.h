//
//  BSSpeechHistoryListViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>
#import "BSBannerHostingTableViewController.h"

// ---
@class BSSpeechHistoryLogic;
// ---

@interface BSSpeechHistoryListViewControllerIOS : BSBannerHostingTableViewController


@property (nonatomic,weak) BSSpeechHistoryLogic* speechHistoryLogic;

@end

