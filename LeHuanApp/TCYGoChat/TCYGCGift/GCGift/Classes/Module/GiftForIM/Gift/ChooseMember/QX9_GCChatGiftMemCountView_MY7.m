//
//  GCChatGiftMemCountView.m
//  GCGift
//
//  Created by xqh on 2022/4/2.
//

#import "QX9_GCChatGiftMemCountView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCFamilyDetailModel.h>

@implementation QX9_GCChatGiftMemCountView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    UILabel *lab = [UILabel new];
    lab.tag = 1001;
    lab.font = GCFont_Semibold(12);
    lab.textColor = GCColor_Text3;
    lab.text = @"选择送礼对象";
    [self addSubview:lab];
    
    UIImageView *imgV = [UIImageView new];
    imgV.tag = 1002;
    imgV.image = [GCModuleService imageNamed:@"icon_arrow_right_12"];
    [self addSubview:imgV];
    
    
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(14);
        make.centerY.offset(0);
        make.right.equalTo(imgV.mas_left).offset(-4);
    }];

    [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(12);
    }];
    
    UILabel *labTotal = [UILabel new];
    labTotal.tag = 1003;
    labTotal.font = GCFont_Semibold(12);
    labTotal.textColor = GCColor_Text3;
    labTotal.text = @"共1人";
    labTotal.textAlignment = NSTextAlignmentRight;
    [self addSubview:labTotal];

    [labTotal setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    [labTotal mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(imgV.mas_left).offset(-4);
        make.centerY.offset(0);
    }];

}


- (void)attachWithIcons:(NSArray *)members {
    NSInteger count = members.count;
    UIView *lab = [self viewWithTag:1001];
    lab.hidden = count != 0;

    UILabel *labTotal = [self viewWithTag:1003];
    labTotal.hidden = count == 0;
    labTotal.text = [NSString stringWithFormat:@"共%ld人",count];
    
    UIView *imgV = [self viewWithTag:1002];
    if (count == 0) {
        [imgV mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-10);
        }];
        
    } else {
        [imgV mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-4);
        }];
        
    }
    for (UIView *v in self.subviews) {
        if (v.tag > 2000) {
            [v removeFromSuperview];
        }
    }

    int leftPading = 8;//22 36
    
    NSUInteger minCount = MIN(members.count, 3);
    for (int i = 0; i < minCount; i ++) {
        GCFamilyMemberModel *model = members[i];
        NSString *avatar = model.info.avatar;
        UIImageView *imgV = [UIImageView new];
        imgV.tag = 2000 + leftPading;
        [imgV sd_setImageWithURL:[NSURL URLWithString:avatar]];
        [imgV roundCornerRadius:10 borderWidth:1 borderColor:UIColor.whiteColor];
        [self addSubview:imgV];
        
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(leftPading + i*14);
            make.centerY.offset(0);
            make.height.width.mas_equalTo(20);
            if (i == minCount - 1) {
                make.right.equalTo(labTotal.mas_left).offset(-6);
            }
        }];
    }
    
}




@end
