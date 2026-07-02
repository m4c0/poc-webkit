#import <AppKit/AppKit.h>
#import <WebKit/WebKit.h>

// Allegedly this would trigger the autofill
@interface WKWebView (PrivateCredentialStorage)
- (void)_setCanUseCredentialStorage:(BOOL)canUse;
@end
// But it might require injection of something like this:
//
// const user = document.querySelector('input[type="email"], input[type="text"]');
// user.setAttribute('autocomplete', 'username');
// const pass = document.querySelector('input[type="password"]');
// pass.setAttribute('autocomplete', 'current-password');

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

  // [WKWebsiteDataStore removeDataStoreForIdentifier:uuid completionHandler:^(NSError * e) {}];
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
    // TODO: store unsafely then read when app starts?
  }];
  [webView evaluateJavaScript:@"document.cookie"
            completionHandler:^(id o, NSError * e) {
    NSLog(@"js %@ %@", o, e);
  }];
}
- (void)viewDidLoad {
  NSLog(@"load");

  //WKWebsiteDataStore * store = [WKWebsiteDataStore nonPersistentDataStore];
  //WKWebsiteDataStore * store = [WKWebsiteDataStore defaultDataStore];
  
  NSUUID * uuid = [[NSUUID alloc] initWithUUIDString:@"11111111-2222-3333-4444-555555555555"];
  WKWebsiteDataStore * store = [WKWebsiteDataStore dataStoreForIdentifier:uuid];
  //[store restoreData:nsdata completionHandler:^(NSError * e) {}];

  [store.httpCookieStore addObserver:self];

  WKWebViewConfiguration * config = [WKWebViewConfiguration new];
  config.websiteDataStore = store;
  config.limitsNavigationsToAppBoundDomains = YES;

  POCView * v = [[POCView alloc] initWithFrame:CGRectMake(0, 0, 600, 800)
                                 configuration:config];
  [v _setCanUseCredentialStorage:YES];
  self.view = v;
}
- (void)viewDidAppear {
  NSLog(@"appear");
  WKWebView * v = (WKWebView *)self.view;

  v.navigationDelegate = self;

  NSURL * url = [NSURL URLWithString:@"https://instagram.com"];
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
