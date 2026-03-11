//
//  GCUserInfoAuthCell.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import "GCUserInfoAuthCell.h"


#import "GCPublic.h"



@interface GCUserInfoAuthCell ()


/// 认证项数组
@property (nonatomic, strong) NSArray * itemArr;

@end


@implementation GCUserInfoAuthCell

/// 设置数据
/// @param userDetail 数据
- (void)setCellData:(GCUserDetailModel *)userDetail title:(NSString *)title {
    
    /**
     已认证的标识展示在前，未认证的标识展示在后。
     已认证＞未认证;
     真人认证＞实名认证＞手机认证＞学历认证＞车辆认证＞房产认证。
     */
    self.titleLab.text  = title;
    
    for (UIView * subView in self.contentView.subviews) {
        if ([subView isKindOfClass:[UIButton class]]) {
            [subView removeFromSuperview];
        }
    }

    
    
    NSArray * itemArr = @[
        @{@"title":@"真人",@"icon":userDetail.user.realAuth?@"authReal":@"authRealUnAuth",@"tag":@(GCUserInfoAuthTypeReal),@"isAuth":@(userDetail.user.realAuth)},
        @{@"title":@"实名",@"icon":userDetail.user.idAuth?@"authRealName":@"authRealNameUnAuth",@"tag":@(GCUserInfoAuthTypeNameReal),@"isAuth":@(userDetail.user.idAuth)},
        @{@"title":@"已绑定",@"icon":userDetail.user.phoneAuth?@"authPhoneBand":@"authPhoneBandUnAuth",@"tag":@(GCUserInfoAuthTypePhoneBand),@"isAuth":@(userDetail.user.phoneAuth)}];
    //排序 已认证>未认证  真人 实名 手机
    NSSortDescriptor * sortAuth = [[NSSortDescriptor alloc] initWithKey:@"isAuth" ascending:NO];
    NSSortDescriptor * sortType = [[NSSortDescriptor alloc] initWithKey:@"tag" ascending:YES];
    
    itemArr = [itemArr sortedArrayUsingDescriptors:@[sortAuth,sortType]];
    
    self.itemArr = itemArr;
    
    UIButton * previousBtn = nil;
    for (int i = 0; i < itemArr.count; i ++) {
        NSDictionary * dic =  itemArr[i];
        UIButton * btn = [self createBtnWithIcon:[UIImage imageNamed:dic[@"icon"]]];
        btn.tag = i;
        [self.cornerView addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            if (previousBtn) {
                make.left.equalTo(previousBtn.mas_right).offset(6);
            } else {
                make.left.offset(16);
            }
            make.top.equalTo(self.titleLab.mas_bottom).offset(12);
            
            if (i == itemArr.count - 1)
                make.bottom.offset(-30);
            
        }];
        previousBtn = btn;
        
    }
    
    
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
       
    }
    return self;
}


- (UIButton *)createBtnWithIcon:(UIImage *)icon {

    UIButton * btn = [UIButton new];
    [btn setImage:icon forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
    btn.layer.cornerRadius = 5;
    btn.clipsToBounds = YES;

    return btn;
}

#pragma mark- Event
- (void)btnClick:(UIButton *)sender {
    


    NSDictionary * dic = self.itemArr[sender.tag];
    
    !self.itemClickBlk?:self.itemClickBlk([dic[@"tag"] intValue], [dic[@"isAuth"] boolValue]);
}

#pragma mark- Getting


@end
