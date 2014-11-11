//
//  BSSpeechTimerControlWindowController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import <AddressBook/AddressBook.h>

#import "FoundationAdditions.h"
#import "AppKitAdditions.h"
#import "CoreDataAdditions.h"

#import "BSOratorNameTextView.h"

#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSLookupTextField.h"
#import "BSSpeechType.h"
#import "BSSpeechLog.h"

#import "BSUserInterfaceDefaults.h"
#import "BSDisplayTextField.h"
#import "BSSpeechTimerLogic.h"
#import "BSTimeIntervalView.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"
#import "BSTimeIntervalFormatter.h"

@interface BSSpeechTimerControlWindowController ()<NSWindowDelegate,NSControlTextEditingDelegate,NSTextFieldDelegate>


@property (nonatomic,readonly,strong) NSTextField* oratorNameLabel;
@property (nonatomic,readonly,strong) NSTextField* oratorNameTextField;
@property (nonatomic,readonly,strong) NSTextView* oratorNameTextView;

@property (nonatomic,readonly,strong) NSTextField* speechTypeLabel;
@property (nonatomic,readonly,strong) NSPopUpButton* speechTypePopUpButton;

@property (nonatomic,readonly,strong) NSTextField* timerBlinkTimeLabel;
@property (nonatomic,readonly,strong) NSProgressIndicator* timerProgressIndicator;
@property (nonatomic,readonly,strong) NSButton* startButton;
@property (nonatomic,readonly,strong) NSButton* stopButton;
@property (nonatomic,readonly,strong) NSButton* flagButton;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;
@property (nonatomic,strong) NSArray* oratorNamesCompletion;
@property (nonatomic,strong) NSMutableDictionary* oratorNamesCompletionToAddressBookID;

@property (nonatomic,copy) NSString* selectedOratorName;
@property (nonatomic,copy) NSString* previousOratorText;
@property (nonatomic,copy) NSString* selectedOratorRecordID;
@property (nonatomic) BOOL oratorNameLookupInProgress;

// this may point to NSTextView which doesn't support weak references
@property (nonatomic,strong) NSControl* oratorNameFieldEditor;

@end


@implementation BSSpeechTimerControlWindowController {
    NSArray* _speechTypesForSelection;
    NSURL* _selectedSpeechTypeURI;
}


+(NSUInteger) defaultWindowStyleMask
{
    return NSTitledWindowMask|NSUtilityWindowMask|NSClosableWindowMask|NSResizableWindowMask| NSMiniaturizableWindowMask;
}


+(NSRect) defaultFrameRectForScreen:(NSScreen*) screen
{
    if (!screen) {
        screen = [NSScreen mainScreen];
    }
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSRect timerControlFrame = [params[@"timerControlWindowContentRect"] rectValue];
    NSSize windowGap = [params[@"windowGapSize"] sizeValue];
    NSRect screenFrame = [screen visibleFrame];
    // place at bottom-right on the main screen.
    timerControlFrame.origin.y = screenFrame.origin.y + windowGap.height;
    timerControlFrame.origin.x = screenFrame.origin.x + screenFrame.size.width - windowGap.width - timerControlFrame.size.width;
    return timerControlFrame;
}


+(NSCharacterSet*) nameSeparatorCharacterSet
{
    static NSCharacterSet* charSet;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSCharacterSet* whitespace = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        NSCharacterSet* punctuation = [NSCharacterSet punctuationCharacterSet];
        NSMutableCharacterSet* cs = [NSMutableCharacterSet new];
        [cs formUnionWithCharacterSet:whitespace];
        [cs formUnionWithCharacterSet:punctuation];
        charSet = [cs copy];
    });
    return charSet;
}


-(void) loadSpeechTypesSelection
{
    DDLogDebug(@"load speech types");
    if (_speechTypesForSelection) {
        return;
    }
    
    NSManagedObjectContext* objectContext = [self managedObjectContext];
    if (!objectContext) {
        DDLogDebug(@"Nil object context");
        return;
    }

    _speechTypesForSelection = [BSSpeechType listInManagedObjectContext:objectContext];
    if (_speechTypesForSelection.count > 0) {
        NSPopUpButton* speechTypePopupButton = self.speechTypePopUpButton;
        NSMenu* speechTypeMenu = speechTypePopupButton.menu;
        [speechTypeMenu removeAllItems];
        NSMenuItem* selectedItem = nil;
        NSMenuItem* lastItem = nil;
        BSSpeechType* selectedSpeechType = self.selectedSpeechType;
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        for (BSSpeechType* speechType in _speechTypesForSelection) {
            NSMenuItem* menuItem = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(selectSpeechType:) keyEquivalent:@""];
            menuItem.target = self;
            menuItem.representedObject = speechType;
            menuItem.title = BSNotNilString(speechType.speechTypeName);
            [speechTypeMenu addItem:menuItem];
            if (speechType == selectedSpeechType) {
                selectedItem = menuItem;
            }
            lastItem = menuItem;
        }
        if (selectedItem) {
            [speechTypePopupButton selectItem:selectedItem];
            timerLogic.speechType = selectedSpeechType;
        } else {
            [speechTypePopupButton selectItem:lastItem];
            BSSpeechType* lastSpeechType = lastItem.representedObject;
            if (lastSpeechType) {
                timerLogic.speechType = lastSpeechType;
            }
        }
    } else {
        _speechTypesForSelection = nil;
    }
}

/*
 http://stackoverflow.com/questions/18674992/nstextfield-with-auto-suggestions-like-safaris-address-bar
 NSTextField solution candidates:
  * Only provide whole-word completion that is filtered from the suggestions text box
     - Filter the orator name suggestions to only partial names.
     - Create an NSTextField subclass that shows a popup window with an NSTableView showing the suggestions.
 
 Safari-like search field control
 http://bluerope.org/?p=74
 */

-(void) updateLookup
{
    if (self.oratorNameLookupInProgress) {
        return;
    }
    self.oratorNameLookupInProgress = YES;
    NSString* searchString = [self.oratorNameTextField.stringValue copy];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        ABSearchElement* (^searchElementForToken)() = ^(NSString* token){
            ABSearchElement* firstNameLookup = [ABPerson searchElementForProperty:kABFirstNameProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            ABSearchElement* lastNameLookup = [ABPerson searchElementForProperty:kABLastNameProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            ABSearchElement* nickNameLookup = [ABPerson searchElementForProperty:kABNicknameProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];

            ABSearchElement* firstNamePhoneticLookup = [ABPerson searchElementForProperty:kABFirstNamePhoneticProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            ABSearchElement* lastNamePhoneticLookup = [ABPerson searchElementForProperty:kABLastNamePhoneticProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            
            ABSearchElement* elem = [ABSearchElement searchElementForConjunction:kABSearchOr children:@[firstNameLookup,lastNameLookup,nickNameLookup,firstNamePhoneticLookup,lastNamePhoneticLookup]];
            return elem;
        };
        ABSearchElement* search = nil;
        NSArray* tokens = [searchString componentsSeparatedByCharactersInSet:[[self class] nameSeparatorCharacterSet]];
        if(tokens.count > 1) {
            NSMutableArray* childSearchElements = [NSMutableArray arrayWithCapacity:tokens.count];
            for(NSString* token in tokens) {
                if (token.length == 0) {
                    continue;
                }
                [childSearchElements addObject:searchElementForToken(token)];
            }
            if (childSearchElements.count > 0) {
                search = [ABSearchElement searchElementForConjunction:kABSearchAnd children:childSearchElements];
            }
        }
        if (!search) {
            search = searchElementForToken(searchString);
        }
        
        ABAddressBook* addressBook = [ABAddressBook addressBook];
        NSArray* records = [addressBook recordsMatchingSearchElement:search];
        NSUInteger recordsCount = records.count;
        if (recordsCount > 0) {
            NSMutableDictionary* namesMapping = [NSMutableDictionary dictionaryWithCapacity:recordsCount];
            NSMutableDictionary* namesToRecord = [NSMutableDictionary dictionaryWithCapacity:recordsCount];
            for (ABPerson* person in records) {
                if (![person isKindOfClass:[ABPerson class]]) {
                    continue;
                }
                UInt32 flags = (UInt32) [[person valueForProperty:kABPersonFlags] integerValue];
                if (flags & kABShowAsMask) {
                    // not really a person
                    continue;
                }
                NSMutableString* personName = [NSMutableString new];
                NSString* name1 = [person valueForProperty:kABFirstNameProperty];
                NSString* name2 = [person valueForProperty:kABLastNameProperty];
                if (flags & kABLastNameFirst) {
                    // swap names
                    id tmp = name2;
                    name2 = name1;
                    name1 = tmp;
                }
                if (name1.length > 0) {
                    [personName appendString:name1];
                }
                if (name2.length > 0) {
                    if (personName.length > 0) {
                        [personName appendString:@" "];
                    }
                    [personName appendString:name2];
                }
                NSString* recordID = person.uniqueId;
                if (recordID.length > 0) {
                    NSString* name = [personName copy];
                    ABPerson* existingPerson = namesToRecord[name];
                    if (existingPerson) {
                        if ([existingPerson valueForKey:kABEmailProperty]) {
                            continue; // already have email, don't overwrite.
                        }
                    }
                    
                    // make into one object
                    namesMapping[name] = recordID;
                    namesToRecord[name] = person;
                }
            }
            const NSUInteger namesCount = namesMapping.count;
            NSArray* names = [[namesMapping allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                self.oratorNameLookupInProgress = NO;
                if (namesCount > 0) {
                    self.oratorNamesCompletion = names;
                    [self.oratorNamesCompletionToAddressBookID addEntriesFromDictionary:namesMapping];
                    if (!(namesCount == 1 && [searchString isEqualToString:[names firstObject]])) {
                        [self.oratorNameFieldEditor complete:self];
                    }
                }
            }];
        } else {
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                self.oratorNameLookupInProgress = NO;
            }];
        }
    });
}


-(void) updateOratorSuggestions:(NSTimer*) timer
{
    NSTextField* oratorNameTextField = self.oratorNameTextField;
    NSString* newText = oratorNameTextField.stringValue;
    if (![self.previousOratorText isEqualToString:newText]) {
        self.selectedOratorRecordID = nil;
        self.selectedOratorName = nil;
        if (newText.length >= 2) {
            [self updateLookup];
        }
        self.previousOratorText = newText;
        [self updateOratorName];
    }
    
    if (!self.oratorNameFieldEditor) {
        // no longer editing
        [timer invalidate];
    }
}


-(void) updateOratorName
{
    NSString* oratorName = self.oratorNameTextField.stringValue;
    if (oratorName) {
        [self.speechTimerLogic setOratorName:oratorName addressBookRecordID:self.oratorNamesCompletionToAddressBookID[oratorName]];
    }
}


-(void) button:(NSButton*) button setSpeechTimerControlState:(BSSpeechTimerControlButtonState) state
{
    // TODO: set the button images/glyph icons.
    NSString* imageName = nil;
    switch (state) {
        case BSSpeechTimerControlButtonStateStart:
            [button setTitle:NSLocalizedString(@"Start",@"Button Label")];
            imageName = @"BSPlayButtonTemplate.pdf";
            break;
        case BSSpeechTimerControlButtonStateStop:
            [button setTitle:NSLocalizedString(@"Stop",@"Button Label")];
            imageName = @"BSStopButtonTemplate";
            break;
        case BSSpeechTimerControlButtonStatePause:
            [button setTitle:NSLocalizedString(@"Pause",@"Button Label")];
            imageName = @"BSPauseButtonTemplate.pdf";
            break;
        case BSSpeechTimerControlButtonStateResume:
            [button setTitle:NSLocalizedString(@"Resume",@"Button Label")];
            imageName = @"BSResumeButtonTemplate.pdf";
            break;
        case BSSpeechTimerControlButtonStateReset:
            [button setTitle:NSLocalizedString(@"Reset",@"Button Label")];
            imageName = @"BSResetButtonTemplate.pdf";
            break;
        default:
            [button setTitle:@""];
            break;
    }
    if (imageName) {
        [button setImage:[NSImage imageNamed:imageName]];
        [button setImagePosition:NSImageLeft];
    } else {
        [button setImage:nil];
    }
}


-(BOOL) ensureSelectedSpeechType
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (!timerLogic.speechType) {
        BSSpeechType* selected = BSDiveRepresentedObject(self.speechTypePopUpButton.selectedItem, [BSSpeechType class]);
        if (selected) {
            timerLogic.speechType = selected;
            return YES;
        }
    }
    return NO;
}

-(void)reloadData
{
    [super reloadData];
    [self loadSpeechTypesSelection];
    [self updateButtonTexts:nil];
}

#pragma mark Factory Methods

-(NSComboBox*) newComboBox
{
    NSComboBox* box = [[NSComboBox alloc] initWithFrame:NSZeroRect];
    return box;
}

-(NSButton*) newActionButton
{
    NSButton* btn = [[NSButton alloc] initWithFrame:NSZeroRect];
    //btn.buttonType = NSMomentaryChangeButton;
    btn.bezelStyle = NSTexturedRoundedBezelStyle;
    return btn;
}

#pragma mark Notification Handlers

-(void) updateTimerLightsText:(NSNotification*) notification
{
    [super updateTimerLightsText:notification];
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    self.timerBlinkTimeLabel.stringValue = [self.speechTimerLogic.speechLog timeMarkBlinkLabel];
    self.timerProgressIndicator.indeterminate = NO;
}


-(void) updateButtonTexts:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    [self button:self.startButton setSpeechTimerControlState:timerLogic.greenButtonState];
    [self button:self.stopButton setSpeechTimerControlState:timerLogic.redButtonState];
    BSSpeechLog* speechLog = self.speechTimerLogic.speechLog;
    if (speechLog) {
        self.oratorNameTextField.stringValue = BSNotNilString(speechLog.oratorName);
    }
    [self invalidateRestorableState];
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    [super updateTimerDisplay:notification];
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    self.timerProgressIndicator.doubleValue = timerLogic.currentProgress;
}


-(void) reloadSpeechTypes:(NSNotification*) notification
{
    NSManagedObjectContext* managedObjectContext = self.speechTimerLogic.managedObjectContext;
    if ([notification.object managedObjectContext] != managedObjectContext) {
        return;
    }
    // TODO: see whether the selected speech type is still valid
    _speechTypesForSelection = nil;
}


-(void) popUpButtonWillPopUp:(NSNotification*) notification
{
    NSPopUpButton* sender = notification.object;
    if (sender == _speechTypePopUpButton) {
        [self loadSpeechTypesSelection];
    }
}


-(void) speechTypeModified:(NSNotification*) notification
{
    // TODO: check if we have to update the currently selected speech type.
    _speechTypesForSelection = nil;
}

#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
        window.title = NSLocalizedString(@"Timer Controls",@"Window Title");
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        
        NSView* view = window.contentView;

        NSView* currentTimeView = self.currentTimeView;
        BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
        BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
        BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
        NSProgressIndicator* timerProgressIndicator = self.timerProgressIndicator;
        NSTextField* oratorNameLabel = self.oratorNameLabel;
        NSTextField* oratorNameTextField = self.oratorNameTextField;

        NSTextField* speechTypeLabel = self.speechTypeLabel;
        NSPopUpButton* speechTypePopUpButton = self.speechTypePopUpButton;
        NSTextField* timerBlinkTimeLabel = self.timerBlinkTimeLabel;
        
        NSButton* startButton = self.startButton;
        NSButton* stopButton = self.stopButton;
        NSButton* flagButton = self.flagButton;

        [view addSubview:timerIndicatorGreenLabel];
        [view addSubview:timerIndicatorYellowLabel];
        [view addSubview:timerIndicatorRedLabel];

        [view addSubview:currentTimeView];
        [view addSubview:timerProgressIndicator];
        [view addSubview:timerBlinkTimeLabel];
        
        [view addSubview:oratorNameLabel];
        [view addSubview:oratorNameTextField];
        
        [view addSubview:speechTypeLabel];
        [view addSubview:speechTypePopUpButton];
        
        [view addSubview:startButton];
        [view addSubview:stopButton];
        [view addSubview:flagButton];
        
        // If keyboard navigation doesn't work, check in System Preferences, Keyboard, Shortcuts, and make sure that Tab moves focus between all controls.
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerProgressIndicator,timerBlinkTimeLabel,speechTypeLabel,speechTypePopUpButton,oratorNameLabel,oratorNameTextField,startButton,stopButton,flagButton);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, NSView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[NSView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];

        // horizontal layout
        
        // timer indicator widths
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[timerIndicatorGreenLabel]-[timerIndicatorYellowLabel]-[timerIndicatorRedLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:flagButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationLessThanOrEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        // time view
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[timerProgressIndicator]-[timerBlinkTimeLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[oratorNameLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[oratorNameTextField]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[speechTypeLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[speechTypePopUpButton]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[startButton]-[stopButton]-defaultHorizontalSeparatorMetric-[flagButton]-|" options:0 metrics:layoutMetrics views:viewBindings]];

        // vertical layout
        
        // timer indicator tops
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationLessThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        
        [view addConstraint:[NSLayoutConstraint constraintWithItem:currentTimeView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1.62f constant:0]];

        // progress bar
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerBlinkTimeLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressIndicator attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameTextField attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:20]];
        
        // button rows at bottom
        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:flagButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-defaultVerticalMarginMetric-[timerIndicatorGreenLabel]-0-[currentTimeView]-0-[timerProgressIndicator]-[oratorNameLabel]-[oratorNameTextField]-[speechTypeLabel]-0-[speechTypePopUpButton]-[startButton]-defaultVerticalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        // ---
        
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(reloadSpeechTypes:) name:BSSpeechConfigLogicReloadSpeechTypesNotification object:nil];
        [nc addObserver:self selector:@selector(speechTypeModified:) name:BSSpeechTypeModifiedNotification object:nil];
        [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
    }
    return self; 
}


+(instancetype) new
{
    const NSUInteger styleMask = [self defaultWindowStyleMask];
    NSRect contentRect =[NSPanel contentRectForFrameRect:[self defaultFrameRectForScreen:[NSScreen mainScreen]] styleMask:styleMask];

    NSPanel* window = [[NSPanel alloc] initWithContentRect:contentRect styleMask:styleMask backing:NSBackingStoreBuffered defer:YES];
    BSSpeechTimerControlWindowController* ctrl = [[self alloc] initWithWindow:window];
    window.delegate = ctrl;
    return ctrl;
}

#pragma mark State Restoration

-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    BSSpeechType* speechType = self.selectedSpeechType;
    if (!_selectedSpeechTypeURI && speechType) {
        if ([speechType.objectID isTemporaryID]) {
            [speechType.managedObjectContext obtainPermanentIDsForObjects:@[speechType] error:nil];
        }
        _selectedSpeechTypeURI = [speechType.objectID URIRepresentation];
    }
    
    if (_selectedSpeechTypeURI) {
        [coder encodeObject:_selectedSpeechTypeURI forKey:@"selectedSpeechTypeURI"];
    }
}


-(void)restoreStateWithCoder:(NSCoder *)coder
{
    [super restoreStateWithCoder:coder];
    NSURL* selectedSpeechType = [coder decodeObjectOfClass:[NSURL class] forKey:@"selectedSpeechTypeURI"];
    if (selectedSpeechType) {
        _selectedSpeechTypeURI = selectedSpeechType;
    }
}



#pragma mark Property Access

@synthesize oratorNameLabel = _oratorNameLabel;

-(NSTextField *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newDisplayLabel];
        _oratorNameLabel.stringValue = NSLocalizedString(@"Orator",@"Orator Name Label");
    }
    return _oratorNameLabel;
}

@synthesize oratorNameTextField = _oratorNameTextField;

-(NSTextField *)oratorNameTextField
{
    if (!_oratorNameTextField) {
        _oratorNameTextField = [[NSTextField alloc] initWithFrame:NSZeroRect];
        _oratorNameTextField.delegate = self;
        [_oratorNameTextField setFocusRingType:NSFocusRingTypeExterior];
    }
    return _oratorNameTextField;
}

@synthesize oratorNameTextView = _oratorNameTextView;

-(NSTextView *)oratorNameTextView
{
    if (!_oratorNameTextView) {
        _oratorNameTextView = [[BSOratorNameTextView alloc] initWithFrame:NSZeroRect];
        [_oratorNameTextView setFieldEditor:YES];
    }
    return _oratorNameTextView;
}



@synthesize speechTypeLabel = _speechTypeLabel;

-(NSTextField *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [self newDisplayLabel];
        _speechTypeLabel.stringValue = NSLocalizedString(@"Speech Type", @"Speech Type Label");
    }
    return _speechTypeLabel;
}

// TODO: remove the popup button

@synthesize speechTypePopUpButton = _speechTypePopUpButton;

-(NSPopUpButton *)speechTypePopUpButton
{
    if (!_speechTypePopUpButton) {
        _speechTypePopUpButton = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(popUpButtonWillPopUp:) name:NSPopUpButtonWillPopUpNotification object:_speechTypePopUpButton];
    }
    return _speechTypePopUpButton;
}


@synthesize timerBlinkTimeLabel = _timerBlinkTimeLabel;

-(NSTextField *)timerBlinkTimeLabel
{
    if (!_timerBlinkTimeLabel) {
        _timerBlinkTimeLabel = [self newDisplayLabel];
        _timerBlinkTimeLabel.stringValue = @"";
        //[_timerBlinkTimeLabel bind:@"value" toObject:self withKeyPath:@"speechTimerLogic.speechType.timeMarkBlink" options:[[self class]labelBindingOptions]];
        [_timerBlinkTimeLabel.cell setFormatter:[BSTimeIntervalFormatter new]];
    }
    return _timerBlinkTimeLabel;
}

@synthesize timerProgressIndicator = _timerProgressIndicator;

-(NSProgressIndicator *)timerProgressIndicator
{
    if (!_timerProgressIndicator) {
        _timerProgressIndicator = [[NSProgressIndicator alloc] initWithFrame:NSZeroRect];
        _timerProgressIndicator.style = NSProgressIndicatorBarStyle;
        _timerProgressIndicator.displayedWhenStopped = YES;
        _timerProgressIndicator.usesThreadedAnimation = NO;
        _timerProgressIndicator.minValue = 0;
        _timerProgressIndicator.maxValue = 1;
    }
    return _timerProgressIndicator;
}

@synthesize startButton = _startButton;

-(NSButton *)startButton
{
    if (!_startButton) {
        _startButton = [self newActionButton];
        _startButton.target = self;
        _startButton.action = @selector(greenButtonPressed:);
        // coloring the button using CIMonochromeFilter doesn't work well with gray buttons – only shows tint color when clicked
    }
    return _startButton;
}

@synthesize stopButton = _stopButton;


-(NSButton *)stopButton
{
    if (!_stopButton) {
        _stopButton = [self newActionButton];
        _stopButton.target = self;
        _stopButton.action = @selector(redButtonPressed:);
    }
    return _stopButton;
}


@synthesize flagButton = _flagButton;

-(NSButton *)flagButton
{
    if (!_flagButton) {
        _flagButton = [self newActionButton];
        _flagButton.title = NSLocalizedString(@"Signal", @"Flag button");
        _flagButton.target = nil; // first responder
        _flagButton.action = @selector(flagButtonPressed:);
        [_flagButton setImage:[NSImage imageNamed:@"BSSignalButtonTemplate"]];
        [_flagButton setImagePosition:NSImageLeft];
        [_flagButton bind:@"enabled" toObject:self withKeyPath:@"speechTimerLogic.speechTimerControlWindow.visible" options:@{NSAllowsNullArgumentBindingOption: @YES}];
    }
    return _flagButton;
}


-(NSMutableDictionary *)oratorNamesCompletionToAddressBookID
{
    if (!_oratorNamesCompletionToAddressBookID) {
        _oratorNamesCompletionToAddressBookID = [NSMutableDictionary new];
    }
    return _oratorNamesCompletionToAddressBookID;
}


@synthesize selectedSpeechType = _selectedSpeechType;

-(void)setSelectedSpeechType:(BSSpeechType *)selectedSpeechType
{
    if (_selectedSpeechType != selectedSpeechType) {
        [self willChangeValueForKey:@"selectedSpeechType"];
        _selectedSpeechType = selectedSpeechType;
        [self didChangeValueForKey:@"selectedSpeechType"];
        _selectedSpeechTypeURI = nil;
        [self invalidateRestorableState];
    }
}


-(BSSpeechType *)selectedSpeechType
{
    if (!_selectedSpeechType) {
        BSSpeechType* speechType = self.speechTimerLogic.speechType;
        if (speechType) {
            _selectedSpeechType = speechType;
        } else if (_selectedSpeechTypeURI) {
            _selectedSpeechType = (BSSpeechType*) [self.managedObjectContext managedObjectForURIRepresentation:_selectedSpeechTypeURI error:nil];
        }
    }
    return _selectedSpeechType;
}

#pragma mark NSControl Delegate

- (void)controlTextDidBeginEditing:(NSNotification *)aNotification
{
    id sender = aNotification.object;
    if (sender == self.oratorNameTextField) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSTimer* updateTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"oratorNameCompletionDelayInterval"] doubleValue] target:self selector:@selector(updateOratorSuggestions:) userInfo:nil repeats:YES];
        if ([updateTimer respondsToSelector:@selector(setTolerance:)]) {
            [updateTimer setTolerance:[params[@"oratorNameCompletionDelayToleranceInterval"] doubleValue]];
        }
        self.oratorNameFieldEditor = aNotification.userInfo[@"NSFieldEditor"];
    }
}

- (void)controlTextDidChange:(NSNotification *)aNotification
{
    DDLogDebug(@"%@",aNotification);
}


- (void)controlTextDidEndEditing:(NSNotification *)aNotification
{
    id sender = aNotification.object;
    if (sender == self.oratorNameTextField) {
        if ([self.window isVisible]) {
            self.selectedOratorName = [sender stringValue];
            self.oratorNameFieldEditor = nil;
            [self updateOratorName];
        }
    }
}

#pragma mark NSControlTextEditingDelegate

- (BOOL)control:(NSControl *)control textView:(NSTextView *)textView doCommandBySelector:(SEL)command
{
    DDLogDebug(@"control: %@ command: %@",control,NSStringFromSelector(command));
    return NO;
}


- (NSArray *)control:(NSControl *)control textView:(NSTextView *)textView completions:(NSArray *)words forPartialWordRange:(NSRange)charRange indexOfSelectedItem:(NSInteger *)index
{
    if (control == self.oratorNameTextField) {
        DDLogDebug(@"words: %@",words);
        if (index) {
            *index = -1;
        }
        return self.oratorNamesCompletion;
    }
    return nil;
}

#pragma mark NSWindowDelegate

- (id)windowWillReturnFieldEditor:(NSWindow *)sender toObject:(id)client
{
    if (client == self.oratorNameTextField) {
        NSTextView* textView = self.oratorNameTextView;
        if ([client conformsToProtocol:@protocol(NSTextViewDelegate)]) {
            textView.delegate = client;
        }
        return textView;
    }
    return nil;
}

#pragma mark NSComboBoxDataSource

#pragma mark NSComboBoxDelegate

#pragma mark Action Handlers

-(void) greenButtonPressed:(id) sender
{
    DDLogDebug(@"Green button: %@",sender);
    [self ensureSelectedSpeechType];
    if (![self.speechTimerLogic greenButtonPressed:sender]) {
        DDLogDebug(@"Speech Type Unselected");
    }
}


-(void) redButtonPressed:(id) sender
{
    DDLogDebug(@"Red Button: %@",sender);
    [self ensureSelectedSpeechType];
    if (![self.speechTimerLogic redButtonPressed:sender]) {
        DDLogDebug(@"Speech Type Unselected");
    }
}


-(void) selectSpeechType:(id) sender
{
    BSSpeechType* selected = BSDiveRepresentedObject(sender, [BSSpeechType class]);
    if (selected) {
        self.speechTimerLogic.speechType = selected;
        self.selectedSpeechType = selected;
    }
}

@end
