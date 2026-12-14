#import "SurfaceApplePlugin.h"
#import <EventKitUI/EventKitUI.h>

@interface SurfaceCalendar : NSObject <EKEventEditViewDelegate>
@property(nonatomic, copy) SurfaceCompletion pending;
@end

@implementation SurfaceCalendar
- (void)eventEditViewController:(EKEventEditViewController *)editor didCompleteWithAction:(EKEventEditViewAction)action {
    [editor dismissViewControllerAnimated:YES completion:^{
        if (self.pending) self.pending(action == EKEventEditViewActionSaved ? @"saved" : @"unconfirmed", nil);
        self.pending = nil;
    }];
}
@end

SURFACE_APPLE_PLUGIN(calendar, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
    static SurfaceCalendar *delegate;
    if ([op isEqualToString:@"show"] && [args[@"timestamp"] isKindOfClass:NSNumber.class]) {
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:[args[@"timestamp"] doubleValue]];
        NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"calshow:%.0f", date.timeIntervalSinceReferenceDate]];
        [UIApplication.sharedApplication openURL:url options:@{} completionHandler:^(BOOL ok) { done(@(ok), nil); }];
        return;
    }
    if (![op isEqualToString:@"add"] || ![args[@"title"] isKindOfClass:NSString.class] ||
        ![args[@"start"] isKindOfClass:NSNumber.class] || ![args[@"end"] isKindOfClass:NSNumber.class] ||
        [args[@"start"] doubleValue] >= [args[@"end"] doubleValue] ||
        ![args[@"location"] isKindOfClass:NSString.class] || ![args[@"description"] isKindOfClass:NSString.class] ||
        ![args[@"waitForResult"] isKindOfClass:NSNumber.class]) { done(nil, @"Invalid event"); return; }
    UIViewController *host = surface_apple_presenter();
    if (!host || delegate.pending) { done(nil, @"Calendar UI unavailable"); return; }
    if (!delegate) delegate = [SurfaceCalendar new];
    // iOS 17's editor saves on behalf of the user without calendar read access.
    EKEventStore *store = [EKEventStore new];
    EKEvent *event = [EKEvent eventWithEventStore:store];
    event.title = args[@"title"];
    event.location = args[@"location"];
    event.notes = args[@"description"];
    event.startDate = [NSDate dateWithTimeIntervalSince1970:[args[@"start"] doubleValue]];
    event.endDate = [NSDate dateWithTimeIntervalSince1970:[args[@"end"] doubleValue]];
    EKEventEditViewController *editor = [EKEventEditViewController new];
    editor.eventStore = store;
    editor.event = event;
    editor.editViewDelegate = delegate;
    editor.modalInPresentation = YES;
    BOOL wait = [args[@"waitForResult"] boolValue];
    if (wait) delegate.pending = done;
    [host presentViewController:editor animated:YES completion:^{ if (!wait) done(@YES, nil); }];
})
