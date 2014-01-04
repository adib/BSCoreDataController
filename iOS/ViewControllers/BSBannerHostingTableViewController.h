//
//  BSBannerHostingTableViewController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 04-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BSAdvertisingManager.h"

@interface BSBannerHostingTableViewController : UIViewController<BSAdvertisingManagerDelegate,UITableViewDataSource,UITableViewDelegate>

- (id)initWithStyle:(UITableViewStyle)style;

@property (nonatomic,readonly,strong) UITableView* tableView;
@end
