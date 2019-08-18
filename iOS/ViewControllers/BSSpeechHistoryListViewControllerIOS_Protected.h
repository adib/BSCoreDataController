//
//  BSSpeechHistoryListViewControllerIOS_Common.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18/8/19.
//  Copyright © 2019 Basil Salad Software. All rights reserved.
//

#ifndef BSSpeechHistoryListViewControllerIOS_Common_h
#define BSSpeechHistoryListViewControllerIOS_Common_h

#import <MessageUI/MessageUI.h>

#import "BSSpeechHistoryListViewControllerIOS.h"


enum {
    BSSpeechHistoryListViewControllerViewTagNone,
};

@interface BSSpeechHistoryListViewControllerIOS ()<MFMailComposeViewControllerDelegate>
@property (nonatomic,weak) UIBarButtonItem* clearButton;
@property (nonatomic,weak) UIBarButtonItem* composeButton;

@property (nonatomic) BOOL viewVisible;
@property (nonatomic) BOOL needsReload;

-(void) layoutNavigationButtons;

@end

#endif /* BSSpeechHistoryListViewControllerIOS_Common_h */
