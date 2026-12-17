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
- (void)openSession:(NSMenuItem *)sender {
  NSArray * tuple = sender.representedObject;

  POCViewController * vc = [POCViewController new];
  vc.title = tuple[0];
  vc.uuid = [[NSUUID alloc] initWithUUIDString:tuple[1]];
  vc.url = [NSURL URLWithString:tuple[2]];
  [self createSession:vc];
}
@end

static NSMenuItem * create_menu_item(NSString * title, NSString * uuid, NSString * url) {
  NSMenuItem * item = [[NSMenuItem alloc] initWithTitle:title
                                                 action:@selector(openSession:)
                                          keyEquivalent:@""];
  item.representedObject = @[title, uuid, url];
  return item;
}

static void run() {
  // Apple menu
  NSMenu * menu = [NSMenu new];

  [menu addItem:create_menu_item(@"Session 1", @"11111111-2222-3333-4444-555555555555", @"https://duck.ai")];
  [menu addItem:create_menu_item(@"Session 2", @"11111111-2222-3333-4444-555555555556", @"https://duck.ai")];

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
