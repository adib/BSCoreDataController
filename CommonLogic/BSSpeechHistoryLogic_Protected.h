//
//  BSSpeechHistoryLogic_Protected.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 22/8/19.
//  Copyright © 2019 Basil Salad Software. All rights reserved.
//

#ifndef BSSpeechHistoryLogic_Protected_h
#define BSSpeechHistoryLogic_Protected_h

#import "BSSpeechHistoryLogic.h"

@interface BSSpeechHistoryLogic ()


@property (nonatomic,strong,readonly) NSMutableArray* dailySpeechHistory;
@property (nonatomic,strong,readonly) NSMutableArray* historyLabels;

@property (nonatomic,strong,readonly) NSDateFormatter* historyLabelDateFormatter;

-(BOOL) loadData;

@end

#endif /* BSSpeechHistoryLogic_Protected_h */
