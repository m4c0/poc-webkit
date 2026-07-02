#import <Foundation/Foundation.h>
#import <Security/Security.h>

int main(int argc, char ** argv) {
  if (argc != 2) {
    fprintf(stderr, "missing host name");
    return 1;
  }

  NSDictionary *query = @{
    (id)kSecClass              : (id)kSecClassInternetPassword,
    (id)kSecAttrServer         : @(argv[1]),
    (id)kSecAttrProtocol       : (id)kSecAttrProtocolHTTPS,
    (id)kSecReturnAttributes   : @YES,
    (id)kSecReturnData         : @NO,
    (id)kSecMatchLimit         : (id)kSecMatchLimitAll,
    (id)kSecAttrSynchronizable : (id)kSecAttrSynchronizableAny,
  };

  CFTypeRef result = NULL;

  // TODO: this might require the com.apple.developer.web-browser entitlement
  OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);
  if (status != errSecSuccess) {
    NSLog(@"SecItemCopyMatching failed: %d", status);
    return 1;
  }

  NSArray * items = (NSArray *)result;
  NSLog(@"credentials found: %lu\n", items.count);
  for (NSDictionary *item in items) {
    NSString * username = item[(id)kSecAttrAccount];
    if (!username) continue;

    NSData * data = item[(id)kSecValueData];
    NSString * password = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (!password) continue;

    // This will print on your stdout. Use it at your own risk
    NSLog(@"-- %@ %@\n", username, password);
  }

  // Storing this here for future ideas
  //
  // NSString *jsAutofill = [NSString stringWithFormat:
  //     @"(() => {"
  //      "  const userField = document.querySelector('input[type=\"email\"], input[type=\"text\"], input[name=\"username\"], id=\"username\"');"
  //      "  const passField = document.querySelector('input[type=\"password\"]');"
  //      "  if (userField) { userField.value = '%@'; userField.dispatchEvent(new Event('input', { bubbles: true })); }"
  //      "  if (passField) { passField.value = '%@'; passField.dispatchEvent(new Event('input', { bubbles: true })); }"
  //      "})();", username, password];

  // [webView evaluateJavaScript:jsAutofill completionHandler:^(id result, NSError *error) {
  //     if (error) {
  //         NSLog(@"DOM Autofill Injection Error: %@", error.localizedDescription);
  //     }
  // }];
}
