#import <AppKit/AppKit.h>
#import <WebKit/WebKit.h>

@interface POCView : WKWebView
@end
@implementation POCView
- (BOOL)acceptsFirstResponder {
  return YES;
}
@end

@interface POCViewController : NSViewController
@property (nonatomic,strong) NSUUID * uuid;
@property (nonatomic,strong) NSURL * url;
@end
@implementation POCViewController
- (void)viewDidLoad {
  WKWebsiteDataStore * store = [WKWebsiteDataStore dataStoreForIdentifier:self.uuid];

  WKWebViewConfiguration * config = [WKWebViewConfiguration new];
  config.websiteDataStore = store;
  config.limitsNavigationsToAppBoundDomains = YES;

  POCView * v = [[POCView alloc] initWithFrame:CGRectZero
                                 configuration:config];
  v.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
  self.view = v;

  NSURLRequest * req = [NSURLRequest requestWithURL:self.url];
  [v loadRequest:req];
}
@end

@interface POCAppDelegate : NSObject<NSApplicationDelegate,NSWindowDelegate>
@property (nonatomic,strong) NSMutableDictionary * windows;
@end
@implementation POCAppDelegate
- (BOOL)windowShouldClose:(NSWindow *)w {
  [w orderOut:nil];
  return NO;
}

- (void)createSession:(POCViewController *)vc {
  if (self.windows[vc.uuid]) {
    [self.windows[vc.uuid] makeKeyAndOrderFront:self.windows[vc.uuid]];
    return;
  }

  NSWindow * w = [NSWindow new];
  w.contentViewController = vc;
  w.delegate = self;
  w.styleMask = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
  w.title = vc.title;

  if (!self.windows) self.windows = [NSMutableDictionary new];
  self.windows[vc.uuid] = w;

  NSRect crect = NSMakeRect(0, 0, 600, 800);
  NSRect frect = [w frameRectForContentRect:crect];
  [w setFrame:frect display:YES];
  [w center];
  [w makeKeyAndOrderFront:w];
}
- (void)session1:(id)evt {
  POCViewController * vc = [POCViewController new];
  vc.title = @"Session 1";
  vc.uuid = [[NSUUID alloc] initWithUUIDString:@"11111111-2222-3333-4444-555555555555"];
  vc.url = [NSURL URLWithString:@"https://duck.ai"];
  [self createSession:vc];
}
- (void)session2:(id)evt {
  POCViewController * vc = [POCViewController new];
  vc.title = @"Session 2";
  vc.uuid = [[NSUUID alloc] initWithUUIDString:@"11111111-2222-3333-4444-555555555556"];
  vc.url = [NSURL URLWithString:@"https://duck.ai"];
  [self createSession:vc];
}
@end

static void run() {
  // Apple menu
  NSMenu * menu = [NSMenu new];

  [menu       addItem:[[NSMenuItem alloc]
        initWithTitle:@"Session 1"
               action:@selector(session1:)
        keyEquivalent:@""]];

  [menu       addItem:[[NSMenuItem alloc]
        initWithTitle:@"Session 2"
               action:@selector(session2:)
        keyEquivalent:@""]];

  [menu addItem:[NSMenuItem separatorItem]];

  [menu       addItem:[[NSMenuItem alloc]
        initWithTitle:@"Quit POC"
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
