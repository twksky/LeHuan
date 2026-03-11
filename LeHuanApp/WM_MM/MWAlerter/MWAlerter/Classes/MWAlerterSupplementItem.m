//
//  MWAlerterSupplementItem.m
//  MWAlerter
//
//  Created by apple on 2022/7/20.
//

#import "MWAlerterSupplementItem.h"

@implementation MWAlerterSupplementItem


/// 构造方法
+ (instancetype)supplementWithContent:(id)content position:(MWAlerterSupplementPosition)position action:(MWAlerterHandler)action {
    MWAlerterSupplementItem *item = MWAlerterSupplementItem.new;
    item.content = content;
    item.position = position;
    item.action = action;
    return item;
}


@end
