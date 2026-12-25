#import <Foundation/Foundation.h>

void CWInstallLaunchGuard(void);
BOOL CWRunCatching(void (^block)(void), NSString *_Nullable *_Nullable reason);
