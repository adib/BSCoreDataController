//
//  BSTimerPickerViewIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//
#import "FoundationAdditions.h"
#import "TimeUtilities.h"
#import "BSTimerPickerViewIOS.h"

enum BSTimerPickerViewSection {
	BSTimerPickerViewSectionHours,
    BSTimerPickerViewSectionHoursLabel,
	BSTimerPickerViewSectionMinutes,
    BSTimerPickerViewSectionMinutesLabel,
	BSTimerPickerViewSectionSeconds,
    BSTimerPickerViewSectionSecondsLabel,
	BSTimerPickerViewSectionEnd
};

@interface BSTimerPickerViewIOS () <UIPickerViewDataSource,UIPickerViewDelegate>

@property (nonatomic,weak) UIPickerView* pickerView;

@property (nonatomic,weak) UILabel* hoursLabel;
@property (nonatomic,weak) UILabel* minutesLabel;
@property (nonatomic,weak) UILabel* secondsLabel;


@property (nonatomic,strong) NSArray* hoursSelect;
@property (nonatomic,strong) NSArray* minutesSelect;
@property (nonatomic,strong) NSArray* secondsSelect;

@end

@implementation BSTimerPickerViewIOS {
    NSUInteger _hoursSelectIndex;
	NSUInteger _minutesSelectIndex;
	NSUInteger _secondsSelectIndex;

}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        
        UIView* view = self;
        UIPickerView* pickerView = [UIPickerView new];
        UILabel* hoursLabel = [UILabel new];
        UILabel* minutesLabel = [UILabel new];
        UILabel* secondsLabel = [UILabel new];

        hoursLabel.text = NSLocalizedString(@"Hours", @"Timer Picker View Label");
        minutesLabel.text = NSLocalizedString(@"Minutes", @"Timer Picker View Label");
        secondsLabel.text = NSLocalizedString(@"Seconds", @"Timer Picker View Label");
        
        UIFont* labelFont = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
        hoursLabel.font = labelFont;
        minutesLabel.font = labelFont;
        secondsLabel.font = labelFont;
        
        self.pickerView = pickerView;
        self.hoursLabel = hoursLabel;
        self.minutesLabel = minutesLabel;
        self.secondsLabel = secondsLabel;
        
        pickerView.delegate = self;
        pickerView.dataSource = self;
        pickerView.showsSelectionIndicator = YES;
        
        [view addSubview:pickerView];
        
        [view addSubview:hoursLabel];
        [view addSubview:minutesLabel];
        [view addSubview:secondsLabel];
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,pickerView,hoursLabel,minutesLabel,secondsLabel);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[UIView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];

        // horizontal constraints
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[pickerView]" options:0 metrics:0 views:viewBindings]];
        CGFloat labelWidthRatio =  1.1f / BSTimerPickerViewSectionEnd;
        [view addConstraint:[NSLayoutConstraint constraintWithItem:hoursLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeWidth multiplier:labelWidthRatio constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:minutesLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeWidth multiplier:labelWidthRatio constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:secondsLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeWidth multiplier:labelWidthRatio constant:0]];
        
        [view addConstraint:[NSLayoutConstraint constraintWithItem:hoursLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeCenterX multiplier:((float)BSTimerPickerViewSectionHoursLabel + 1 ) * 2 /BSTimerPickerViewSectionEnd  constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:minutesLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeCenterX multiplier:((float)BSTimerPickerViewSectionMinutesLabel + 1) * 2 /BSTimerPickerViewSectionEnd  constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:secondsLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeCenterX multiplier:((float)BSTimerPickerViewSectionSecondsLabel + 1) * 2 /BSTimerPickerViewSectionEnd  constant:0]];

        
        // vertical constraints
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[pickerView]|" options:0 metrics:0 views:viewBindings]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:hoursLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:pickerView attribute:NSLayoutAttributeCenterY multiplier:0.84f constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:minutesLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:hoursLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:secondsLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:hoursLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];
    }
    return self;
}


-(id) init
{
    // default to the size of the picker view
    return [self initWithFrame:CGRectMake(0, 0, 320, 216)];
}


#pragma mark Property Access

-(NSTimeInterval) selectedTime {
	int hours   = [[self.hoursSelect objectAtIndex:_hoursSelectIndex] intValue];
	int minutes = [[self.minutesSelect objectAtIndex:_minutesSelectIndex] intValue];
	int seconds = [[self.secondsSelect objectAtIndex:_secondsSelectIndex] intValue];
	
	return hours * 60*60 + minutes * 60 + seconds;
}

- (void) setSelectedTime:(NSTimeInterval) time
{
	[self setSelectedTime:time animated:NO];
}


-(void) setSelectedTime:(NSTimeInterval) time animated:(BOOL) animated
{
	int hours=0,mins=0;
    float secs = 0;
	BSSplitTimeInterval(time, &hours, &mins, &secs);
	NSUInteger hoursSelectCount   = self.hoursSelect.count;
	NSUInteger minutesSelectCount = self.minutesSelect.count;
	NSUInteger secondsSelectCount = self.secondsSelect.count;
    
	for (NSUInteger i=0; i<hoursSelectCount; i++) {
		if ([[self.hoursSelect objectAtIndex:i] intValue] >= hours) {
			_hoursSelectIndex = i;
			break;
		}
	}
	
	for (NSUInteger i=0; i<minutesSelectCount; i++) {
		if ([[self.minutesSelect objectAtIndex:i] intValue] >= mins) {
			_minutesSelectIndex = i;
			break;
		}
	}
	for (NSUInteger i=0; i<secondsSelectCount; i++) {
		if([[self.secondsSelect objectAtIndex:i] intValue] >= secs) {
			_secondsSelectIndex = i;
			break;
		}
	}
    
	DDLogDebug(@"time=%f minutes=%d seconds=%d",time,(int)_minutesSelectIndex,(int)_secondsSelectIndex);
    
	[self.pickerView selectRow:_hoursSelectIndex   inComponent:BSTimerPickerViewSectionHours animated:animated];
	[self.pickerView selectRow:_minutesSelectIndex inComponent:BSTimerPickerViewSectionMinutes animated:animated];
	[self.pickerView selectRow:_secondsSelectIndex inComponent:BSTimerPickerViewSectionSeconds animated:animated];
}


-(NSArray*) hoursSelect
{
	if (_hoursSelect == nil)  {
		NSMutableArray* result = [NSMutableArray arrayWithCapacity:24];
		for (int i=0; i<=23; i++) {
			NSString* str = [NSString stringWithFormat:@"%d",i];
			[result addObject:str];
		}
		_hoursSelect = result;
	}
	return _hoursSelect;
}

-(NSArray*) minutesSelect
{
	if(_minutesSelect == nil) {
		NSMutableArray* result = [NSMutableArray arrayWithCapacity:60];
		for (int i=0;i<=59;i++) {
			NSString* str = [NSString stringWithFormat:@"%d",i];
			[result addObject:str];
		}
		_minutesSelect = result;
		
	}
	return _minutesSelect;
}


-(NSArray*) secondsSelect
{
	if (_secondsSelect == nil) {
		int min = 0;
		int max = 60;
		NSMutableArray* result = [NSMutableArray arrayWithCapacity:(max - min) + 1];
		for (int i=min;i<max;i+=5) {
			NSString* str = [NSString stringWithFormat:@"%d",i];
			[result addObject:str];
		}
		_secondsSelect = result;
	}
	return _secondsSelect;
}


#pragma mark UIPickerViewDataSource


- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
	// two components: minutes and seconds
	return BSTimerPickerViewSectionEnd;
}

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
	switch (component) {
		case BSTimerPickerViewSectionHours:
			return [self.hoursSelect count];
			break;
		case BSTimerPickerViewSectionMinutes:
			return [self.minutesSelect count];
			break;
		case BSTimerPickerViewSectionSeconds:
			return [self.secondsSelect count];
			break;
	}
    return 0;
}


#pragma mark UIPickerViewDelegate


- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component
{
	switch (component) {
		case BSTimerPickerViewSectionHours:
			_hoursSelectIndex = row;
			break;
		case BSTimerPickerViewSectionMinutes:
			_minutesSelectIndex = row;
			break;
		case BSTimerPickerViewSectionSeconds:
			_secondsSelectIndex = row;
			break;
	}
    [self.delegate timerPickerViewSelectedTimeDidChange:self];
}


- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component
{
	switch (component) {
		case BSTimerPickerViewSectionHours:
			return [self.hoursSelect objectAtIndex:row];
			break;
		case BSTimerPickerViewSectionMinutes:
			return [self.minutesSelect objectAtIndex:row];
			break;
		case BSTimerPickerViewSectionSeconds:
			return [self.secondsSelect objectAtIndex:row];
			break;
	}
    return @"";
}

@end
