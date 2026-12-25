#import "LaunchGuard.h"
#import <UIKit/UIKit.h>

static void CWWriteLaunchLog(NSString *text) {
    NSArray<NSString *> *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *directory = paths.firstObject;
    if (directory.length == 0) {
        return;
    }
    NSString *path = [directory stringByAppendingPathComponent:@"cake_launch.txt"];
    NSString *line = [NSString stringWithFormat:@"%@ %@\n", [NSDate date], text];
    NSData *data = [line dataUsingEncoding:NSUTF8StringEncoding];
    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [data writeToFile:path atomically:YES];
        return;
    }
    NSFileHandle *handle = [NSFileHandle fileHandleForWritingAtPath:path];
    [handle seekToEndOfFile];
    [handle writeData:data];
    [handle closeFile];
}

static void CWUncaughtException(NSException *exception) {
    NSString *text = [NSString stringWithFormat:@"uncaught %@: %@\n%@",
                      exception.name,
                      exception.reason ?: @"",
                      exception.callStackSymbols];
    CWWriteLaunchLog(text);
}

void CWInstallLaunchGuard(void) {
    NSSetUncaughtExceptionHandler(&CWUncaughtException);
    CWWriteLaunchLog(@"native launch");
}

BOOL CWRunCatching(void (^block)(void), NSString **reason) {
    @try {
        block();
        return YES;
    } @catch (NSException *exception) {
        NSString *text = [NSString stringWithFormat:@"%@: %@", exception.name, exception.reason ?: @""];
        CWWriteLaunchLog(text);
        if (reason != NULL) {
            *reason = text;
        }
        return NO;
    }
}
