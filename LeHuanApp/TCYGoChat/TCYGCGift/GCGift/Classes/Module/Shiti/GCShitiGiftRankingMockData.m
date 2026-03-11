//
//  GCShitiGiftRankingMockData.m
//  GCGift
//
//  Created on 2024.
//  排行榜Mock数据实现（临时，用于测试，之后要删除）
//

#import "GCShitiGiftRankingMockData.h"

@implementation GCShitiGiftRankingMockData

+ (NSArray<GCShitiGiftRankModel *> *)mockWeekRankList {
    NSMutableArray *list = [NSMutableArray array];
    
    // 第一名
    GCShitiGiftRankModel *rank1 = [[GCShitiGiftRankModel alloc] init];
    rank1.rank = 1;
    rank1.account = @"123456";
    rank1.avatar = @"https://via.placeholder.com/100";
    rank1.value = 50000;
    rank1.diff = 0;
    rank1.mask = YES;
    rank1.robot = NO;
    [list addObject:rank1];
    
    // 第二名
    GCShitiGiftRankModel *rank2 = [[GCShitiGiftRankModel alloc] init];
    rank2.rank = 2;
    rank2.account = @"234567";
    rank2.avatar = @"https://via.placeholder.com/100";
    rank2.value = 45000;
    rank2.diff = 5000;
    rank2.mask = YES;
    rank2.robot = NO;
    [list addObject:rank2];
    
    // 第三名
    GCShitiGiftRankModel *rank3 = [[GCShitiGiftRankModel alloc] init];
    rank3.rank = 3;
    rank3.account = @"345678";
    rank3.avatar = @"https://via.placeholder.com/100";
    rank3.value = 40000;
    rank3.diff = 5000;
    rank3.mask = YES;
    rank3.robot = NO;
    [list addObject:rank3];
    
    // 第四名
    GCShitiGiftRankModel *rank4 = [[GCShitiGiftRankModel alloc] init];
    rank4.rank = 4;
    rank4.account = @"456789";
    rank4.avatar = @"https://via.placeholder.com/100";
    rank4.value = 35000;
    rank4.diff = 5000;
    rank4.mask = YES;
    rank4.robot = NO;
    [list addObject:rank4];
    
    // 第五名
    GCShitiGiftRankModel *rank5 = [[GCShitiGiftRankModel alloc] init];
    rank5.rank = 5;
    rank5.account = @"567890";
    rank5.avatar = @"https://via.placeholder.com/100";
    rank5.value = 30000;
    rank5.diff = 5000;
    rank5.mask = YES;
    rank5.robot = NO;
    [list addObject:rank5];
    
    // 第六名
    GCShitiGiftRankModel *rank6 = [[GCShitiGiftRankModel alloc] init];
    rank6.rank = 6;
    rank6.account = @"678901";
    rank6.avatar = @"https://via.placeholder.com/100";
    rank6.value = 25000;
    rank6.diff = 5000;
    rank6.mask = YES;
    rank6.robot = NO;
    [list addObject:rank6];
    
    return list;
}

+ (GCShitiGiftRankModel *)mockMyWeekRank {
    GCShitiGiftRankModel *myRank = [[GCShitiGiftRankModel alloc] init];
    myRank.rank = 99;
    myRank.account = @"123456";
    myRank.avatar = @"https://via.placeholder.com/100";
    myRank.value = 42683;
    myRank.diff = 300;
    myRank.mask = NO; // 自己的不打码
    myRank.robot = NO;
    return myRank;
}

+ (NSArray<GCShitiGiftRankModel *> *)mockMonthRankList {
    NSMutableArray *list = [NSMutableArray array];
    
    // 第一名
    GCShitiGiftRankModel *rank1 = [[GCShitiGiftRankModel alloc] init];
    rank1.rank = 1;
    rank1.account = @"111111";
    rank1.avatar = @"https://via.placeholder.com/100";
    rank1.value = 200000;
    rank1.diff = 0;
    rank1.mask = YES;
    rank1.robot = NO;
    [list addObject:rank1];
    
    // 第二名
    GCShitiGiftRankModel *rank2 = [[GCShitiGiftRankModel alloc] init];
    rank2.rank = 2;
    rank2.account = @"222222";
    rank2.avatar = @"https://via.placeholder.com/100";
    rank2.value = 180000;
    rank2.diff = 20000;
    rank2.mask = YES;
    rank2.robot = NO;
    [list addObject:rank2];
    
    // 第三名
    GCShitiGiftRankModel *rank3 = [[GCShitiGiftRankModel alloc] init];
    rank3.rank = 3;
    rank3.account = @"333333";
    rank3.avatar = @"https://via.placeholder.com/100";
    rank3.value = 160000;
    rank3.diff = 20000;
    rank3.mask = YES;
    rank3.robot = NO;
    [list addObject:rank3];
    
    // 第四名
    GCShitiGiftRankModel *rank4 = [[GCShitiGiftRankModel alloc] init];
    rank4.rank = 4;
    rank4.account = @"444444";
    rank4.avatar = @"https://via.placeholder.com/100";
    rank4.value = 140000;
    rank4.diff = 20000;
    rank4.mask = YES;
    rank4.robot = NO;
    [list addObject:rank4];
    
    // 第五名
    GCShitiGiftRankModel *rank5 = [[GCShitiGiftRankModel alloc] init];
    rank5.rank = 5;
    rank5.account = @"555555";
    rank5.avatar = @"https://via.placeholder.com/100";
    rank5.value = 120000;
    rank5.diff = 20000;
    rank5.mask = YES;
    rank5.robot = NO;
    [list addObject:rank5];
    
    // 第六名
    GCShitiGiftRankModel *rank6 = [[GCShitiGiftRankModel alloc] init];
    rank6.rank = 6;
    rank6.account = @"666666";
    rank6.avatar = @"https://via.placeholder.com/100";
    rank6.value = 100000;
    rank6.diff = 20000;
    rank6.mask = YES;
    rank6.robot = NO;
    [list addObject:rank6];
    
    return list;
}

+ (GCShitiGiftRankModel *)mockMyMonthRank {
    GCShitiGiftRankModel *myRank = [[GCShitiGiftRankModel alloc] init];
    myRank.rank = 88;
    myRank.account = @"123456";
    myRank.avatar = @"https://via.placeholder.com/100";
    myRank.value = 85000;
    myRank.diff = 15000;
    myRank.mask = NO; // 自己的不打码
    myRank.robot = NO;
    return myRank;
}

@end








