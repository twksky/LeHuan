//
//  GCSignInTaskListModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/24.
//

#import "QX9_GCSignInTaskListModel_MY7.h"

@implementation QX9_GCSignInTaskListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"rewards" : [GCSignInTaskItem class],
    };
}


- (int32_t)signDays {
    int32_t signDays = self.days % 7;
    //连续签到7天后回到第一天重新开始
    if (self.today) {
        signDays = self.days % 8;
        if (self.days > 7 && self.today) {
            signDays += 1;
        }
    }else if(self.days>=7 && self.today == 0){
        signDays = self.days % 7;
    }
    return signDays;
}

@end

@implementation GCSignInTaskItem

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"rewardId" : @"id",
    };
}

@end
