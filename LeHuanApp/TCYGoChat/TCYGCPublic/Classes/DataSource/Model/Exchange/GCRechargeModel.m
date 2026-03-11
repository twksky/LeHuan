//
//  GCRechargeModel.m
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//

#import "GCRechargeModel.h"

@implementation GCRechargeModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"products" : [GCRechargeItemModel class],
    };
}

@end

@implementation GCRechargeItemModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"firstExtGive" : [NSString class],
    };
}




- (NSString *)getSuccessMsg
{
    //成功
    NSString * msg = @"";
    if (self.isFirst && self.firstExtGive.count) {
        //首充
        NSString * firstExtStr = [self.firstExtGive componentsJoinedByString:@","];
        msg =  [NSString stringWithFormat:@"已成功充值%lld金币，\n%@ 马上去聊天吧~",self.coin/100,(firstExtStr.length > 3)? [NSString stringWithFormat:@"%@，\n",firstExtStr]:@""];
    } else {
        if (self.extCoin/100) {
            msg =  [NSString stringWithFormat:@"已成功充值%lld金币，\n额外赠送%lld金币，\n马上去聊天吧~",self.coin/100, self.extCoin/100];
        } else {
            msg =  [NSString stringWithFormat:@"已成功充值%lld金币\n马上去聊天吧~",self.coin/100];
        }
    }
    return msg;
}




@end
