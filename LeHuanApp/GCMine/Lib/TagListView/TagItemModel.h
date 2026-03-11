//
//  TagItemModel.h
//
//  Created by Yufei on 2022/1/13.
//  Copyright © 2022 ghx. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TagItemModel : NSObject

@property (nonatomic, copy) NSString * str;
@property (nonatomic, strong) UIColor * fontColor;
@property (nonatomic, strong) UIColor * fontSelColor;
@property (nonatomic, strong) UIColor * bgColor;
@property (nonatomic, strong) UIColor * bgSelColor;
@property (nonatomic, assign) BOOL isSelect;

- (instancetype)initWithStr:(NSString *)str;

@end

NS_ASSUME_NONNULL_END
