//
//  GCFamilyRecAlert.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/26.
//

#import "QX9_GCFamilyRecAlert_MY7.h"
#import <MWAlerter/MWAlerter.h>

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>

@implementation QX9_GCFamilyRecAlert_MY7


///  推荐家族弹窗
/// @param title 标题
/// @param des 描述
/// @param itemArr 推荐项
/// @param applyAllAction 一键申请回调
/// @param closeAction 关闭按钮点击回调
+ (void)alertRecommendFamilysWithTitle:(NSString *)title
                                   des:(NSString *)des
                               itemArr:(NSArray <GCFamilyRecItem *> *)itemArr
                        applyAllAction:(void(^)(NSArray <GCFamilyRecItem *> * itemArr, void(^applyCallBackBlk)(void)))applyAllAction
                           closeAction:(void(^)(NSInteger index))closeAction {
    
    CGFloat bgVW = Screen_W - 2*58;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.backgroundColor = [UIColor clearColor];

    UIView * bgCornerV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgCornerV.backgroundColor = [UIColor whiteColor];

    bgCornerV.layer.cornerRadius = 16;
    bgCornerV.clipsToBounds = YES;
    [bgV addSubview:bgCornerV];
    [bgCornerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(bgV);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(22);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [bgCornerV addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
        make.top.offset(26);
    }];
    titleLab.text =title;
    
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text1;
    desLab.font = GCFont_Regular(14);
    desLab.textAlignment = NSTextAlignmentCenter;
    desLab.numberOfLines = 0;
    [bgCornerV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
        make.top.equalTo(titleLab.mas_bottom).offset(16);
        make.height.mas_equalTo(66);
    }];
    desLab.text = des;
   
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCIMModuleService imageNamed:@"alertClose"] forState:UIControlStateNormal];

    [bgCornerV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.offset(16);
        make.width.height.mas_equalTo(20);
    }];

    UIImageView * desImgV = [UIImageView new];
    desImgV.image = [GCIMModuleService imageNamed:@"alertRecommendTitle"];
    [bgCornerV addSubview:desImgV];
    [desImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(desLab.mas_bottom).offset(9);
    }];
    
    
    //推荐 项
    NSInteger numOfLine = 3; //一行多少个
    CGFloat leftSpace = 26;
    CGFloat betweenXSpace = 23;
    CGFloat btnW = (bgVW - betweenXSpace*(numOfLine - 1) - 2*leftSpace)/numOfLine;
    CGFloat btnH = btnW + 20;
    
    NSArray * dataArr = itemArr;
    
    UIButton * lastBtn = nil;
    for (int i = 0 ;i < dataArr.count && i < 3; i ++) {
        
        //列
        int lineNum = i%numOfLine;
        
        
        UIButton * itemBtn = [UIButton new];
        itemBtn.tag = i;
        
        itemBtn.layer.cornerRadius = 8;
        itemBtn.clipsToBounds = YES;

        [bgCornerV addSubview:itemBtn];
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            //x
            make.left.offset((btnW + betweenXSpace)*lineNum + leftSpace);
            //y
            make.top.equalTo(desImgV.mas_bottom).offset(18);
            
            make.height.mas_equalTo(btnH);
            make.width.mas_equalTo(btnW);

        }];
        GCFamilyRecItem * item = dataArr[i];
        
        
        UIImageView * btnImgV = [UIImageView new];
        [itemBtn addSubview:btnImgV];
        [btnImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.right.offset(0);
            make.height.equalTo(btnImgV.mas_width).multipliedBy(1);
        }];
        btnImgV.layer.cornerRadius = 5;
        btnImgV.clipsToBounds = YES;
        [btnImgV sd_setImageWithURL:[NSURL URLWithString:[item.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
        
        UILabel * nameLab = [UILabel new];
        nameLab.textColor = GCColor_Text3;
        nameLab.font = GCFont_Regular(10);
        [itemBtn addSubview:nameLab];
        [nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(2);
            make.right.offset(-2);
            make.top.equalTo(btnImgV.mas_bottom).offset(4);
        }];
        nameLab.text = item.name;
        
        //项点击
//        [itemBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
//
//
//        }];
        
        if (i == dataArr.count - 1) {
            lastBtn = itemBtn;
        }
        
    }
    

    //申请按钮
    UIButton * applyBtn = [UIButton new];

    [applyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [applyBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    [applyBtn setTitle:@"一键申请" forState:UIControlStateNormal];
    
    applyBtn.titleLabel.font = GCFont_Regular(16);
    [bgCornerV addSubview:applyBtn];
    [applyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        if (lastBtn) {
            make.top.equalTo(lastBtn.mas_bottom).offset(16);
        } else {
            make.top.equalTo(desLab.mas_bottom).offset(16);
        }
        make.left.offset(36);
        make.right.offset(-36);
        make.height.mas_equalTo(50);
        make.bottom.offset(-26);
    }];
    applyBtn.layer.cornerRadius = 10;
    applyBtn.clipsToBounds = YES;
    

    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;


    MWAlerter * alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];

    WeakSelf(alert);
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];
    
    //申请结果回调
    void(^privateApplyCallBackBlk)(void);
    privateApplyCallBackBlk = ^(void) {
        //回调
        [alert hide];
    };
    
    [applyBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        !applyAllAction?:applyAllAction(itemArr,privateApplyCallBackBlk);
    }];
    
}

@end
