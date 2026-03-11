//
//  MWAmrRecordConfig.m
//  MWAmrRecord
//
//  Created by MOiMac on 2021/4/30.
//

#import "MWAmrRecordConfig.h"
#import <MWAmrRecord/MWAmrRecordDefines.h>

@implementation MWAmrRecordConfig

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.progressDuration = 1.0;
        self.recordChildPath = kChildPath;
        self.playProgressDuration = 0.1;
    }
    return self;
}
@end
