//
//  GCUserInfoIntroduceCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoIntroduceCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <AFNetworking/UIButton+AFNetworking.h>

static int64_t const IntroduceImageTag = 100000;

@interface QX9_GCUserInfoIntroduceCell_MY7 ()

@property (nonatomic, strong) NSMutableArray * imgArr;


@end

@implementation QX9_GCUserInfoIntroduceCell_MY7


//========================================================旧版本==================================================
///// 设置数据
///// @param userInfo 数据
///// @param statusTitle 审核中，显示“审核中”，否则空
//- (void)setCellData:(GCUserModel *)userInfo title:(NSString *)title statusTitle:(NSString *)statusTitle {
//
//    self.titleLab.text = title;
//
//    for (UIView * subView in self.contentView.subviews) {
//        if (subView != self.titleLab && subView != self.rightArrowImgV) {
//            [subView removeFromSuperview];
//        }
//    }
//
//    // 审核中
//    UILabel *statusLab = [[UILabel alloc] init];
//    statusLab.textColor = GCColor_Text3;
//    statusLab.font = GCFont_Regular(12);
//    [self.contentView addSubview:statusLab];
//    [statusLab mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.right.equalTo(self.rightArrowImgV.mas_left);
//        make.centerY.equalTo(self.titleLab);
//    }];
//    statusLab.text = statusTitle;
//
//    UILabel * desLab = [UILabel new];
//    desLab.numberOfLines = 0;
//    desLab.font = GCFont_Regular(14);
//    desLab.textColor = GCColor_Text1;
//    [self.contentView addSubview:desLab];
//    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.titleLab.mas_bottom).offset(12);
//        make.left.offset(16);
//        make.right.offset(-16);
//    }];
//
//    //自我介绍 格式
////    {"text":@"内容",@"pic1":@"图1",@"pic2":@"图2"}
////    {"text":"我是大帅逼","pic1":"http://qxfile1.biaoliapp.cn/common/9e10443a15d1bad6f505d698d86ba750.jpeg"}
//
//
//    NSDictionary *introduce = [NSDictionary dictionaryWithJson:userInfo.introduction deleteSpecialChar:YES];
//
//    NSString * content =  introduce[@"text"];
//    NSString * pic1Url =  introduce[@"pic1"];
//    NSString * pic2Url =  introduce[@"pic2"];
//
//    if (pic1Url.length && pic2Url.length) {
//        pic1Url =  [pic1Url gc_imageUrlWithQuality:60];
//        pic2Url =  [pic2Url gc_imageUrlWithQuality:60];
//    }
//    if (pic1Url.length && !pic2Url.length) {
//        pic1Url =  [pic1Url gc_imageUrlWithQuality:80];
//    }
//
//
//    NSMutableArray * imgUrlArr = [NSMutableArray array];
//    self.imgArr = [NSMutableArray array];
//    if (pic1Url.length) {
//        [imgUrlArr addObject:pic1Url];
//        [self.imgArr addObject:pic1Url];
//    }
//    if (pic2Url.length) {
//        [imgUrlArr addObject:pic2Url];
//        [self.imgArr addObject:pic2Url];
//    }
//
//    if (content.length) {
//        desLab.text = content;
//        desLab.textColor = GCColor_Text1;
//    } else {
//        desLab.text = @"添加自我介绍可以让更多人了解并关注你哦~";
//        desLab.textColor = GCColor_Text3;
//    }
//
//    if (!imgUrlArr.count) {
//        [desLab mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.bottom.offset(-30);
//        }];
//        return;
//    }
//
//    UIButton * previousBtn = nil;
//    int i = 0;
//    for (NSString * url in imgUrlArr) {
//        //按钮
//        UIButton * imgBtn = [UIButton new];
//
//        imgBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
//        imgBtn.contentHorizontalAlignment= UIControlContentHorizontalAlignmentFill;//水平方向拉伸
//        imgBtn.contentVerticalAlignment = UIControlContentVerticalAlignmentFill;//垂直方向拉伸
//        [imgBtn setBackgroundColor:GCColor_Background];
//        imgBtn.tag = i;
//        [imgBtn addTarget:self action:@selector(imgClickAction:) forControlEvents:UIControlEventTouchUpInside];
//
//        imgBtn.layer.cornerRadius = 8;
//        imgBtn.clipsToBounds = YES;
//        [self.contentView addSubview:imgBtn];
//
//        [imgBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//            if (previousBtn) {
//                make.top.equalTo(previousBtn.mas_bottom).offset(10);
//            } else {
//                make.top.equalTo(desLab.mas_bottom).offset(10);
//            }
//            make.left.offset(16);
//            make.right.offset(-16);
//
//            make.height.equalTo(imgBtn.mas_width).multipliedBy(1.2);
//
//            if (i == imgUrlArr.count - 1) {
//                make.bottom.offset(-30);
//            }
//        }];
//        [imgBtn setImageForState:UIControlStateNormal withURL:[NSURL URLWithString:url]];
//        previousBtn = imgBtn;
//
//        i ++;
//    }
//
//}

//========================================================旧版本==================================================


/// 设置数据
/// @param userInfo 数据
/// @param statusTitle 审核中，显示“审核中”，否则空
- (void)setCellData:(GCUserModel *)userInfo title:(NSString *)title statusTitle:(NSString *)statusTitle {
    
    self.titleLab.text = title;

    for (UIView * subView in self.contentView.subviews) {
        if (subView != self.titleLab && subView != self.rightArrowImgV) {
            [subView removeFromSuperview];
        }
    }
    
    // 审核中
    UILabel *statusLab = [[UILabel alloc] init];
    statusLab.textColor = GCColor_Text3;
    statusLab.font = GCFont_Regular(12);
    [self.contentView addSubview:statusLab];
    [statusLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rightArrowImgV.mas_left);
        make.centerY.equalTo(self.titleLab);
    }];
    statusLab.text = statusTitle;
    
    UILabel * desLab = [UILabel new];
    desLab.numberOfLines = 0;
    desLab.font = GCFont_Regular(14);
    desLab.textColor = GCColor_Text1;
    [self.contentView addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(12);
        make.left.offset(16);
        make.right.offset(-16);
    }];
    
    //自我介绍 格式
//    {"text":@"内容",@"pic1":@"图1",@"pic2":@"图2"}
//    {"text":"我是大帅逼","pic1":"http://qxfile1.biaoliapp.cn/common/9e10443a15d1bad6f505d698d86ba750.jpeg"}

    NSDictionary *introduce = [NSDictionary dictionaryWithJson:userInfo.introduction deleteSpecialChar:YES];
 
    NSString * content =  introduce[@"text"];
    NSString * pic1Url =  introduce[@"pic1"];
    NSString * pic2Url =  introduce[@"pic2"];
    
    if (pic1Url.length && pic2Url.length) {
        pic1Url =  [pic1Url gc_imageUrlWithQuality:60];
        pic2Url =  [pic2Url gc_imageUrlWithQuality:60];
    }
    if (pic1Url.length && !pic2Url.length) {
        pic1Url =  [pic1Url gc_imageUrlWithQuality:80];
    }
    
    
    NSMutableArray * imgUrlArr = [NSMutableArray array];
    self.imgArr = [NSMutableArray array];
    if (pic1Url.length) {
        [imgUrlArr addObject:pic1Url];
        [self.imgArr addObject:pic1Url];
    }
    if (pic2Url.length) {
        [imgUrlArr addObject:pic2Url];
        [self.imgArr addObject:pic2Url];
    }
    
    if (content.length) {
        desLab.text = content;
        desLab.textColor = GCColor_Text1;
    } else {
        desLab.text = @"添加自我介绍可以让更多人了解并关注你哦~";
        desLab.textColor = GCColor_Text3;
    }

    if (!imgUrlArr.count) {
        [desLab mas_updateConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-30);
        }];
        return;
    }
    
   // UIButton * previousBtn = nil;
    UIImageView *previousImg = nil;
    CGFloat imgWidth = Screen_W-2*16;
    CGFloat imgHeight = imgWidth *1.1;
    
    int i = 0;
    for (NSString * url in imgUrlArr) {
        //按钮
        UIImageView * introduceImg = UIImageView.new;

        introduceImg.contentMode = UIViewContentModeScaleAspectFill;
        introduceImg.backgroundColor = GCColor_Background;
        introduceImg.tag = i + IntroduceImageTag;
        introduceImg.layer.cornerRadius = 8;
        introduceImg.clipsToBounds = YES;
        introduceImg.userInteractionEnabled = YES;
        [self.contentView addSubview:introduceImg];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imgClickAction:)];
        [introduceImg addGestureRecognizer:tap];
        
        
        [introduceImg mas_makeConstraints:^(MASConstraintMaker *make) {
            if (previousImg) {
                make.top.equalTo(previousImg.mas_bottom).offset(10);
            } else {
                make.top.equalTo(desLab.mas_bottom).offset(10);
            }
            make.centerX.equalTo(self.contentView.mas_centerX);
            make.width.equalTo(@(imgWidth));
            make.height.equalTo(@(imgHeight));

            
            if (i == imgUrlArr.count - 1) {
                make.bottom.offset(-30);
            }
        }];
       // [imgBtn setImageForState:UIControlStateNormal withURL:[NSURL URLWithString:url]];
        [introduceImg sd_setImageWithURL:[NSURL URLWithString:url]];
        
        previousImg = introduceImg;
       
        i ++;
    }
    
}


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
       
    }
    return self;
}

#pragma mark- Event
//- (void)imgClickAction:(UIButton *)sender {
//    !self.itemImgClickBlk?:self.itemImgClickBlk(self.imgArr[sender.tag],sender.tag);
//}


- (void)imgClickAction:(UITapGestureRecognizer *)tap {
    
    UIView *tapView = tap.view;
    
    NSInteger tag = tapView.tag - IntroduceImageTag;
    
    !self.itemImgClickBlk?:self.itemImgClickBlk(self.imgArr[tag],tag);
}


- (UIView *)getBrowerIndex:(NSInteger)index
{
    return [self.contentView viewWithTag:IntroduceImageTag+index];
}
#pragma mark- Getting

@end
