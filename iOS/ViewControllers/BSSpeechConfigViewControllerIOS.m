//
//  BSSpeechConfigViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechConfigViewControllerIOS.h"
#import "BSSpeechType.h"
#import "BSSpeechTypeCellViewIOS.h"
#import "BSSpeechTypeEditViewControllerIOS.h"
#import "BSSpeechConfigViewControllerIOS_Protected.h"


@interface BSSpeechConfigViewControllerIOS()<BSFMUserInteractionContextProvider>

@end


@implementation BSSpeechConfigViewControllerIOS {
    
}


-(void) reloadData
{
    _speechTypes = nil;
    [self.tableView reloadData];
}

+(NSString*) speechTypeCellIdentifier
{
    return @"speechTypeCell";
}


+(NSString*) addItemCellIdentifier
{
    return @"addItemCell";
}


-(void) showShowSpeechTypeEditForModel:(BSSpeechType*) model animated:(BOOL) animated
{
    BSSpeechTypeEditViewControllerIOS* ctrl = [BSSpeechTypeEditViewControllerIOS new];
    ctrl.speechType = model;
    [self.navigationController pushViewController:ctrl animated:animated];
}


-(void) addSpeechTypeAtRow:(NSInteger) row
{
    UITableView* tableView = self.tableView;
    NSMutableArray* speechTypes = self.speechTypes;
    NSIndexPath* indexPath = [NSIndexPath indexPathForRow:row inSection:0];
    // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    NSManagedObjectContext* objectContext = self.speechConfigLogic.managedObjectContext;
    BSSpeechType* speechType = [BSSpeechType insertInManagedObjectContext:objectContext];
    speechType.itemOrder = @(row);
    [self showShowSpeechTypeEditForModel:speechType animated:YES];
    [[NSOperationQueue mainQueue] performSelector:@selector(addOperationWithBlock:) withObject:^{
        [speechTypes insertObject:speechType atIndex:row];
        [tableView insertRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        self.editingIndexPath = indexPath;
    } afterDelay:0.5f];
}


#pragma mark Notification Handlers

-(void) documentAvailable:(NSNotification*) notification
{
//    BSSpeechTimerDataController* ctrl = notification.object;
//    self.speechConfigLogic = ctrl.speechConfigLogic;
    [self reloadData];
}



-(void) reloadSpeechTypes:(NSNotification*) notification
{
    if (notification.object != self.speechConfigLogic) {
        return;
    }
    [self reloadData];
}

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    UITableView* tableView = self.tableView;
    tableView.rowHeight = [BSSpeechTypeCellViewIOS defaultHeight];
    [tableView reloadData];
}

#pragma mark UITableViewController

-(id) init
{
    return [self initWithStyle:UITableViewStylePlain];
}


-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


- (void)viewDidLoad
{
    [super viewDidLoad];
    UITableView* const tableView = self.tableView;
    
    [tableView registerClass:[BSSpeechTypeCellViewIOS class] forCellReuseIdentifier:[[self class] speechTypeCellIdentifier]];
    [tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:[[self class] addItemCellIdentifier]];

    tableView.rowHeight = [BSSpeechTypeCellViewIOS defaultHeight];
    
    UIBarButtonItem* addButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(handleAddSpeechType:)];
    self.addButton = addButton;
    [self configureNavigationButtons];
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    [nc addObserver:self selector:@selector(reloadSpeechTypes:) name:BSSpeechConfigLogicReloadSpeechTypesNotification object:nil];
    [nc addObserver:self selector:@selector(contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];
}

-(void) configureNavigationButtons
{
    // subclasses will override
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark UIViewController

-(void)setEditing:(BOOL)editing animated:(BOOL)animated
{
    void(^editingHandler)(BOOL) = ^(BOOL featureValid) {
        [self.speechConfigLogic.analytics recordSpeechTypeToggleEditMode:editing featureValid:featureValid];
        UITableView* tableView = self.tableView;
        if (!featureValid) {
            [super setEditing:NO animated:animated];
            [tableView setEditing:NO animated:animated];
            return;
        }
        [super setEditing:editing animated:animated];
        NSArray* indexPaths = @[[NSIndexPath indexPathForRow:self.speechTypes.count inSection:0]];
        [tableView setEditing:editing animated:animated];
        if (editing) {
            [tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:animated ? UITableViewRowAnimationAutomatic : UITableViewRowAnimationNone];
            if(@available(iOS 13.0,* )) {
                self.modalInPresentation = YES;
            }
        } else {
            [tableView deleteRowsAtIndexPaths:indexPaths withRowAnimation:animated ? UITableViewRowAnimationAutomatic : UITableViewRowAnimationNone];
            if(@available(iOS 13.0,* )) {
                self.modalInPresentation = NO;
            }
        }
    };
#ifdef BETA_VERSION
    editingHandler(YES);
#else
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesPromotionProductID, BSFMPurchaseInteractionOptionNone, self ,^(BOOL featureValid) {
        if (featureValid) {
            editingHandler(YES);
        } else {
            BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID, BSFMPurchaseInteractionOptionPromptToPurchase, nil, editingHandler);
        }
    });
#endif
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    DDLogDebug(@"animated: %d",animated);
    NSIndexPath* editingIndexPath = self.editingIndexPath;
    if (editingIndexPath) {
        [self.tableView reloadRowsAtIndexPaths:@[editingIndexPath] withRowAnimation:UITableViewRowAnimationNone];
        self.editingIndexPath = nil;
    }
    DDLogDebug(@"object context: %@",self.speechConfigLogic.managedObjectContext);
}

-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    
}

-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
}

#pragma mark NSObject


#pragma mark Property Access

@synthesize speechTypes = _speechTypes;

-(NSMutableArray *)speechTypes
{
    if (!_speechTypes) {
        NSManagedObjectContext* objectContext = self.speechConfigLogic.managedObjectContext;
        if (objectContext) {
            _speechTypes = [[BSSpeechType listInManagedObjectContext:objectContext] mutableCopy];
        }
    }
    return _speechTypes;
}


#pragma mark - Table View Delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSInteger row = [indexPath row];
	if (self.editing) {
		// Don't maintain the selection. We will navigate to a new view so there's no reason to keep the selection here.
		BOOL animated = NO;

        NSArray* speechTypes = self.speechTypes;
        if (row < speechTypes.count) {
            BSSpeechType* model = speechTypes[row];
            self.editingIndexPath = indexPath;
            [self showShowSpeechTypeEditForModel:model animated:YES];
        } else {
            // don't do anything.
            animated = YES;
        }
        [tableView deselectRowAtIndexPath:indexPath animated:animated];
        
	} else {
        // This will give the user visual feedback that the cell was selected but fade out to indicate that no
        // action is taken.
#ifndef NDEBUG
        NSArray* speechTypes = self.speechTypes;
        if (row < speechTypes.count) {
            BSSpeechType* model = speechTypes[row];
            DDLogDebug(@"selected: %@",model);
        }
#endif
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
	}
}

- (void)tableView:(UITableView *)tableView accessoryButtonTappedForRowWithIndexPath:(NSIndexPath *)indexPath
{
	[self tableView:tableView didSelectRowAtIndexPath:indexPath];
}


#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (tableView.editing) {
        // Return the number of rows in the section.
        return self.speechTypes.count + 1;
    }
    // Return the number of rows in the section.
    return self.speechTypes.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSUInteger row = [indexPath row];
    NSArray* speechTypes = self.speechTypes;
    NSUInteger speechTypesCount = speechTypes.count;
    if (row < speechTypesCount) {
        BSSpeechTypeCellViewIOS *cell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTypeCellIdentifier] forIndexPath:indexPath];
        BSSpeechType* item = self.speechTypes[row];
        [cell populateFromTimerModel:item];
        cell.editingAccessoryType = UITableViewCellAccessoryDetailDisclosureButton;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    } else {
        // the "Add" cell
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:[[self class] addItemCellIdentifier] forIndexPath:indexPath];
        cell.editingAccessoryType = UITableViewCellAccessoryDetailDisclosureButton;
        cell.accessoryType = UITableViewCellAccessoryNone;
        cell.textLabel.text = NSLocalizedString(@"New Speech Type",@"Speech Config new cell default title");
        return cell;
    }
}

/*
- (UITableViewCellAccessoryType)tableView:(UITableView *)tableView accessoryTypeForRowWithIndexPath:(NSIndexPath *)indexPath
{
	return self.editing ? UITableViewCellAccessoryDetailDisclosureButton : UITableViewCellAccessoryNone;
}
 */

// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return tableView.editing;
}



// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    void(^validHandler)(BOOL) = ^(BOOL featureValid) {
        if (editingStyle == UITableViewCellEditingStyleDelete) {
            [self.speechConfigLogic.analytics recordSpeechTypeEditCompletedWithFeatureValid:featureValid];
        } else if(editingStyle == UITableViewCellEditingStyleInsert) {
            [self.speechConfigLogic.analytics recordSpeechTypeDeleteCompletedWithFeatureValid:featureValid];
        }
        
        if (!featureValid) {
            return;
        }
        NSMutableArray* speechTypes = self.speechTypes;
        NSInteger row = [indexPath row];
        if (editingStyle == UITableViewCellEditingStyleDelete) {
            // Delete the row from the data source
            BSSpeechType* speechType = speechTypes[row];
            [tableView beginUpdates];
            [speechTypes removeObjectAtIndex:row];
            [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
            [tableView endUpdates];
            dispatch_async(dispatch_get_main_queue(), ^{
                [speechType.managedObjectContext deleteObject:speechType];
            });
        }
        else if (editingStyle == UITableViewCellEditingStyleInsert) {
            [self addSpeechTypeAtRow:row];
        }
    };
    
#ifdef BETA_VERSION
    validHandler(YES);
#else
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesPromotionProductID,BSFMPurchaseInteractionOptionNone, self ,^(BOOL featureValid) {
        if (featureValid) {
            validHandler(YES);
        } else {
            BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID, BSFMPurchaseInteractionOptionPromptToPurchase, self, validHandler);
        }
    });
#endif
}


- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSInteger row = [indexPath row];
    NSMutableArray* speechTypes = self.speechTypes;
    if (row >= speechTypes.count) {
        return UITableViewCellEditingStyleInsert;
    }
    return UITableViewCellEditingStyleDelete;
}

/*
// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
}
*/


// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSInteger row = [indexPath row];
    if (row < self.speechTypes.count) {
        return YES;
    }
    return NO;
}



- (NSIndexPath *)tableView:(UITableView *)tableView targetIndexPathForMoveFromRowAtIndexPath:(NSIndexPath *)sourceIndexPath
	   toProposedIndexPath:(NSIndexPath *)proposedDestinationIndexPath
{
	NSUInteger sectionCount = self.speechTypes.count;
	// Check to see if the source and destination sections match. If not, retarget to either the top of the source
	// section (if the destination is above the source) or the bottom of the source section if not.
	if (sourceIndexPath.section != proposedDestinationIndexPath.section) {
		NSUInteger rowInSourceSection = (sourceIndexPath.section > proposedDestinationIndexPath.section) ? 0 :
		sectionCount - 1;
		return [NSIndexPath indexPathForRow:rowInSourceSection inSection:sourceIndexPath.section];
		// Check for moving to the placeholder row. If so, retarget to just above that row.
	} else if (proposedDestinationIndexPath.row >= sectionCount) {
		return [NSIndexPath indexPathForRow:sectionCount - 1 inSection:sourceIndexPath.section];
	}
	// Allow the proposed destination.
	return proposedDestinationIndexPath;
}

- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath
	  toIndexPath:(NSIndexPath *)toIndexPath {
	if (fromIndexPath.section == toIndexPath.section) {
        NSMutableArray* speechTypes = self.speechTypes;
        NSInteger fromRow = [fromIndexPath row];
        NSInteger toRow = [toIndexPath row];
        BSSpeechType* fromItem = speechTypes[fromRow];
        BSSpeechType* toItem = speechTypes[toRow];
        NSNumber* fromItemOrder = fromItem.itemOrder;
        fromItem.itemOrder = toItem.itemOrder;
        toItem.itemOrder = fromItemOrder;
        [speechTypes exchangeObjectAtIndex:fromRow withObjectAtIndex:toRow];
	}
}


#pragma mark - BSFMUserInteractionContextProvider


-(UIWindowScene* _Nullable) sceneInvokingFeatureValidation API_AVAILABLE(ios(13.0));
{
    return self.view.window.windowScene;
}


/*
#pragma mark - Navigation

// In a story board-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}

 */

#pragma mark Action Handlers

-(void) handleAddSpeechType:(id) sender
{
    void(^validHandler)(BOOL) = ^(BOOL featureValid) {
        [self.speechConfigLogic.analytics recordSpeechTypeCreateWithFeatureValid:featureValid];
        if (!featureValid) {
            return;
        }
        [self addSpeechTypeAtRow:self.speechTypes.count];
    };
#ifdef BETA_VERSION
    validHandler(YES);
#else
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesPromotionProductID,BSFMPurchaseInteractionOptionNone, self, ^(BOOL featureValid) {
        if (featureValid) {
            validHandler(YES);
        } else {
            BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionPromptToPurchase, self, validHandler);
        }
    });
#endif
}

@end
