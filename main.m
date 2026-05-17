#import <AppKit/AppKit.h>
#import <WebKit/WebKit.h>

@interface POCView : WKWebView
@end
@implementation POCView
- (BOOL)acceptsFirstResponder {
  return YES;
}
@end

@interface POCAppDelegate : NSObject<NSApplicationDelegate>
@end
@implementation POCAppDelegate
- (void)applicationWillTerminate:(NSApplication *)app {
}
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)app {
  return YES;
}
@end

static void run() {
  NSDictionary * info = [[NSBundle mainBundle] infoDictionary];
  NSString * name = info[@"CFBundleDisplayName"];
  if (!name) name = info[@"CFBundleName"];
  if (!name) name = @"App";

  WKWebsiteDataStore * store = [WKWebsiteDataStore nonPersistentDataStore];

  WKWebViewConfiguration * config = [WKWebViewConfiguration new];
  config.websiteDataStore = store;
  config.limitsNavigationsToAppBoundDomains = YES;

  POCView * v = [[POCView alloc] initWithFrame:CGRectMake(0, 0, 0, 0)
                                 configuration:config];

  NSURL * url = [NSURL URLWithString:@"https://duck.ai"];
  NSURLRequest * req = [NSURLRequest requestWithURL:url];
  [v loadRequest:req];

  NSWindow * w = [NSWindow new];
  w.contentView = v;
  w.styleMask = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable;

  NSRect crect = NSMakeRect(0, 0, 600, 800);
  NSRect frect = [w frameRectForContentRect:crect];
  [w setFrame:frect display:YES];
  [w center];
  [w makeKeyAndOrderFront:w];

  // Apple menu
  NSMenu * menu = [NSMenu new];
  [menu       addItem:[[NSMenuItem alloc]
        initWithTitle:[@"Quit " stringByAppendingString:name]
               action:@selector(terminate:)
        keyEquivalent:@"q"]];

  NSMenuItem * item = [NSMenuItem new];
  item.submenu = menu;

  NSMenu * bar = [NSMenu new];
  [bar addItem:item];

  NSApplication * a = [NSApplication sharedApplication];
  a.delegate = [POCAppDelegate new];
  a.mainMenu = bar;
  [a activateIgnoringOtherApps:YES];
  [a run];
}

int main() {
  @autoreleasepool {
    run();
  }
}
