//
//  GCYtdIncomeItem.h
//  GCPublic
//
//  Created by Apple on 2023/11/7.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCYtdIncomeItem : NSObject
@property (nonatomic, assign)float income;
@property (nonatomic, strong)NSString *text;
@property (nonatomic, strong)NSString *title;
@end

NS_ASSUME_NONNULL_END
