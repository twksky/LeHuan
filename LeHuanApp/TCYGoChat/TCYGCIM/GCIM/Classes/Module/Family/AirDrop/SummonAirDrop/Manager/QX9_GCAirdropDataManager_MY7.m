//
//  GCAirdropDataManager.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/25.
//

#import "QX9_GCAirdropDataManager_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCCommonDatabase.h>

@implementation QX9_GCAirdropDataManager_MY7

/// 更新缓存数据 【增量】
/// @param arr 更新的数据
+ (void)updateWithArr:(NSArray <GCAirdropItem *> *)arr {
    

    if (arr.count) {
        
        NSMutableArray <GCAirdropItem *> * cacheArr = [NSMutableArray arrayWithArray:MWCache.airdropArr];
        
        for (GCAirdropItem * item in arr) {
            
            NSPredicate * pre = [NSPredicate predicateWithFormat:@"%K=%lld",@"airdropId",item.airdropId];
            NSArray * resultArr = [cacheArr filteredArrayUsingPredicate:pre];
            
            if (resultArr.count) {
                GCAirdropItem * currItem = [resultArr firstObject];
                if (item.status == GCAirdropStatusOff) {
                    //移除
                    [cacheArr removeObjectsInArray:resultArr];
                } else {
                    //修改
                    [cacheArr replaceObjectAtIndex:[cacheArr indexOfObject:currItem] withObject:item];
                }
                
            } else {
                //新增
                if (item.status != GCAirdropStatusOff) {
                    [cacheArr addObject:item];
                }
            }
        }
        
        //排序
        NSSortDescriptor * sortDes = [NSSortDescriptor sortDescriptorWithKey:GCKeyPath(GCAirdropItem.new, rank) ascending:YES];
        NSSortDescriptor * sortUpdateTimeDes = [NSSortDescriptor sortDescriptorWithKey:GCKeyPath(GCAirdropItem.new, updateTime) ascending:NO];
        cacheArr = [NSMutableArray arrayWithArray:[cacheArr sortedArrayUsingDescriptors:@[sortDes,sortUpdateTimeDes]]];

        MWCache.airdropArr = cacheArr;
    }

}


/// 获取空投列表数据
+ (NSArray <GCAirdropItem *> *)getAirdropList {
    
    return MWCache.airdropArr;
    
}

@end
