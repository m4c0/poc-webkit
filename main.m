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
  NSLog(@"T");
}
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)app {
  return YES;
}
@end

@interface POCViewController : NSViewController<WKHTTPCookieStoreObserver,WKNavigationDelegate>
@end
@implementation POCViewController
- (void)dump {
  WKWebView * webView = (WKWebView *)self.view;
  NSLog(@"dump %@", webView.configuration.websiteDataStore.httpCookieStore);
  [webView.configuration.websiteDataStore.httpCookieStore getAllCookies:^(id p) {
    NSLog(@"NN %@", p);
  }];
  NSSet<NSString *> * all = [WKWebsiteDataStore allWebsiteDataTypes];
  [webView.configuration.websiteDataStore fetchDataRecordsOfTypes:all
                                                completionHandler:^(NSArray<WKWebsiteDataRecord *> * p) {
    NSLog(@"FC %@", p);
  }];
  all = [NSSet setWithObject:WKWebsiteDataTypeLocalStorage];
  [webView.configuration.websiteDataStore fetchDataOfTypes:all
                                      completionHandler:^(NSData * d, NSError * err) {
    NSLog(@"FD %@ %@", d, err);
  }];
  [webView evaluateJavaScript:@"document.cookie"
            completionHandler:^(id o, NSError * e) {
    NSLog(@"js %@ %@", o, e);
  }];
  [webView evaluateJavaScript:@"localStorage.duckaiHasAgreedToTerms = true"
            completionHandler:^(id o, NSError * e) {}];
  [webView evaluateJavaScript:@"localStorage.aichatPromoDismissal = JSON.stringify({\"allPromosDismissed\": true})"
            completionHandler:^(id o, NSError * e) {
              NSLog(@"%@", e);
            }];
}
- (void)viewDidLoad {
  NSLog(@"load");

  WKWebsiteDataStore * store = [WKWebsiteDataStore nonPersistentDataStore];
  //WKWebsiteDataStore * store = [WKWebsiteDataStore defaultDataStore];
  [store.httpCookieStore addObserver:self];

  WKWebViewConfiguration * config = [WKWebViewConfiguration new];
  config.websiteDataStore = store;
  config.limitsNavigationsToAppBoundDomains = YES;

  POCView * v = [[POCView alloc] initWithFrame:CGRectMake(0, 0, 600, 800)
                                 configuration:config];
  self.view = v;
}
- (void)viewDidAppear {
  NSLog(@"appear");
  WKWebView * v = (WKWebView *)self.view;

  v.navigationDelegate = self;

  NSURL * url = [NSURL URLWithString:@"https://duck.ai"];
  NSURLRequest * req = [NSURLRequest requestWithURL:url];
  [v loadRequest:req];
}
- (void)viewWillDisappear {
  NSLog(@"W %@", self.view);
  [self dump];
}
- (void)viewDidDisappear {
  NSLog(@"D %@", self.view);
  [self dump];
}
- (void)cookiesDidChangeInCookieStore:(WKHTTPCookieStore *)cookieStore {
  NSLog(@"C %@", self.view);
  [self dump];
}
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
  NSLog(@"N %@", self.view);
  [self dump];
}

@end

static void run() {
  POCViewController * vc = [POCViewController new];

  NSWindow * w = [NSWindow new];
  w.contentViewController = vc;
  w.styleMask = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable;

  NSRect crect = NSMakeRect(0, 0, 600, 800);
  NSRect frect = [w frameRectForContentRect:crect];
  [w setFrame:frect display:YES];
  [w center];
  [w makeKeyAndOrderFront:w];

  // Apple menu
  NSMenu * menu = [NSMenu new];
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
