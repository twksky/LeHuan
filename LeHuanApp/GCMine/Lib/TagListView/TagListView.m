//
//  TagListView.m
//
//
//  Created by Yufei on 2022/1/13.
//  Copyright © 2022 ghx. All rights reserved.
//

#import "TagListView.h"
#import <Objc/runtime.h>

#if __has_include(<Masonry/Masonry.h>)
#import <Masonry/Masonry.h>
#endif


#define KBtnTag            1000
#define R_G_B_16(rgbValue)\
\
[UIColor colorWithRed:((float)((rgbValue & 0xFF0000) >> 16))/255.0 \
green:((float)((rgbValue & 0xFF00) >> 8))/255.0 \
blue:((float)(rgbValue & 0xFF))/255.0 \
alpha:1.0]


#pragma mark-
@interface UIButton (GBTagListViewButton)

@property (nonatomic, strong) TagItemModel * data;

@end

@implementation UIButton (GBTagListViewButton)

- (void)setData:(TagItemModel *)data {
    objc_setAssociatedObject(self, @selector(data), data, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (TagItemModel *)data {
    return objc_getAssociatedObject(self, @selector(data));
}

@end

#pragma mark-
@interface TagListView ()

@property (nonatomic, strong) NSMutableArray <TagItemModel *> * tagArr;
@property (nonatomic, strong) NSMutableArray <TagItemModel *> * selTagArr;



@property (nonatomic, assign) CGRect previousFrame;
@property (nonatomic, assign) int totalHeight;

@property (nonatomic, assign) BOOL isExpand;
@property (nonatomic, strong) UIButton * expandBtn;

@end

@implementation TagListView
-(id)initWithFrame:(CGRect)frame{
    
    self = [super initWithFrame:frame];
    if (self) {
        
        self.totalHeight=0;
        self.previousFrame = CGRectZero;
        self.frame=frame;
        self.tagArr=[[NSMutableArray alloc]init];
        
        self.fontColor = [UIColor blackColor];
        self.fontSelColor = [UIColor lightGrayColor];
        self.bgColor = [UIColor lightGrayColor];
        self.bgSelColor = [UIColor grayColor];
        self.itemFont = [UIFont systemFontOfSize:14];
        
        self.maxSelNum = 10;
    }
    return self;
    
    
}

-(void)setTagPrivateWithTagArray:(NSArray <TagItemModel *> *)arr selArr:(NSArray <TagItemModel *> *)selArr {
    //重置内容
    [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.tagArr removeAllObjects];
    
    if (!selArr.count) {
        [self.selTagArr removeAllObjects];
        self.selTagArr = [NSMutableArray arrayWithArray:selArr];
    } else {
        self.selTagArr = [NSMutableArray arrayWithArray:selArr];
    }
    
    
    self.previousFrame = CGRectMake(self.edgeInset.left, self.edgeInset.top, 0, 0);
    self.totalHeight = 0;
    
    //重新初始化视图
    [self.tagArr addObjectsFromArray:arr];
    
    __block int showLines = 1;
    
    [arr enumerateObjectsUsingBlock:^(TagItemModel * data, NSUInteger idx, BOOL *stop) {
        
        UIButton*tagBtn=[UIButton buttonWithType:UIButtonTypeCustom];
        tagBtn.frame=CGRectZero;
        
        tagBtn.data = data;
        
        if(_signalTagColor){
            //可以单一设置tag的颜色
            tagBtn.backgroundColor=_signalTagColor;
        }else{
            //tag颜色多样
            tagBtn.backgroundColor=[UIColor colorWithRed:random()%255/255.0 green:random()%255/255.0 blue:random()%255/255.0 alpha:1];
        }
        
        tagBtn.backgroundColor = data.bgColor?:self.bgColor;
     
        tagBtn.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        [tagBtn setTitleColor:data.fontColor?:self.fontColor forState:UIControlStateNormal];
        [tagBtn setTitleColor:data.fontSelColor?:self.fontSelColor forState:UIControlStateSelected];
        tagBtn.titleLabel.font= self.itemFont;
        [tagBtn addTarget:self action:@selector(tagBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [tagBtn setTitle:data.str forState:UIControlStateNormal];
        
        tagBtn.tag=KBtnTag+idx;
        
        //选中
        tagBtn.selected = data.isSelect;
        [self setBtnSelColor:tagBtn];
        
        tagBtn.layer.cornerRadius= self.itemCornerRadio;
//        tagBtn.layer.borderColor=R_G_B_16(0x818181).CGColor;
//        tagBtn.layer.borderWidth=0.3;
        tagBtn.clipsToBounds=YES;
        
        
        if(_canTouch){
            tagBtn.userInteractionEnabled=YES;
            
        }else{
            tagBtn.userInteractionEnabled=NO;
            tagBtn.selected = NO;
            [self setBtnSelColor:tagBtn];
        }
        
        NSDictionary *attrs = @{NSFontAttributeName : self.itemFont?:[UIFont boldSystemFontOfSize:15]};
        CGSize strSize = [data.str sizeWithAttributes:attrs];
        
        strSize.width += self.horPadding*2;
        strSize.height += self.verPadding*2;
        
        if ((strSize.width + self.edgeInset.left + self.edgeInset.right) > self.bounds.size.width) {
            strSize.width = self.bounds.size.width - (self.edgeInset.left + self.edgeInset.right);
            [tagBtn setContentEdgeInsets:UIEdgeInsetsMake(self.verPadding, self.horPadding, self.verPadding, self.horPadding)];
        }
        
        CGRect newRect = CGRectZero;
        
        if (self.previousFrame.origin.x + self.previousFrame.size.width + strSize.width + self.edgeInset.right > self.bounds.size.width) {
            
            //line num
            showLines ++;
            if (self.limitNum < showLines && !self.isExpand && self.limitNum != 0) {
                
                [self setHight:self andHight:self.totalHeight + self.edgeInset.bottom];
                
                
                //添加个展开按钮
                [self addSubview:self.expandBtn];
                
                //判断是否放得下一个按钮
                CGFloat expandBtnW = 50;
                CGFloat previousItemRight = self.previousFrame.origin.x + self.previousFrame.size.width;
                CGFloat previousItemTop = self.previousFrame.origin.y;
                
             
                int i = 1;
                while (previousItemRight + self.edgeInset.right + expandBtnW > self.bounds.size.width) {
                    //超出 往前
                    UIButton * previous =  [self viewWithTag:(KBtnTag+idx - i)];
                    previousItemRight = previous.frame.origin.x + previous.frame.size.width;
                    previousItemTop = previous.frame.origin.y;
                    if (previousItemRight + self.edgeInset.right + expandBtnW > self.bounds.size.width) {
                        [previous removeFromSuperview];
                    }
                    
                    i ++;
                }
                CGFloat btnX = previousItemRight + 10;
                CGFloat btnY = previousItemTop;
                [self.expandBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.left.mas_equalTo(btnX);
                    make.top.mas_equalTo(btnY);
                    make.width.mas_equalTo(expandBtnW);
                    make.height.mas_equalTo(30);
                }];
                
                * stop = YES;
                return;
            }
            
            CGFloat originY = (self.previousFrame.size.width)?
                                (self.previousFrame.origin.y + strSize.height + self.labVerMargin):
                                (self.edgeInset.top);
            
            newRect.origin = CGPointMake(self.edgeInset.left, originY);

            self.totalHeight = originY + strSize.height;

        }
        else {
            CGFloat originX = (self.previousFrame.size.width)?(self.previousFrame.origin.x + self.previousFrame.size.width + self.labHorMargin):self.edgeInset.left;
            newRect.origin = CGPointMake(originX, self.previousFrame.origin.y);
            
        }
        
        if (!self.totalHeight) {
            self.totalHeight = self.edgeInset.top + strSize.height;
        }
        
        
        newRect.size = strSize;
        [tagBtn setFrame:newRect];
        self.previousFrame=tagBtn.frame;
        [self setHight:self andHight:self.totalHeight + self.edgeInset.bottom];
        [self addSubview:tagBtn];
        
    }];
}

-(void)setTagWithTagArray:(NSArray <TagItemModel *> *)arr {
    
    [self setTagPrivateWithTagArray:arr selArr:nil];
    
}

/// 设置默认选中状态
/// @param selArr 选中的
- (void)setTagSelArr:(NSArray <TagItemModel *> *)selArr {
    if (!selArr.count) {
        return;
    }
   __block NSMutableArray * currSelArr = [NSMutableArray array];
    for (TagItemModel * item in selArr) {

        [self.tagArr enumerateObjectsUsingBlock:^(TagItemModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.str isEqual:item.str]) {
                obj.isSelect = YES;
                [currSelArr addObject:obj];
            }
        }];
    }
    NSMutableArray * tmpArr = [NSMutableArray arrayWithArray:self.tagArr];
    [self setTagPrivateWithTagArray:tmpArr selArr:currSelArr];
   
}
#pragma mark- 改变控件高度
- (void)setHight:(UIView *)view andHight:(CGFloat)hight
{
    CGRect tempFrame = view.frame;
    tempFrame.size.height = hight;
    view.frame = tempFrame;
    
#if __has_include(<Masonry/Masonry.h>)

    [self mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(hight);
    }];
    
#endif
}

- (void)setBtnSelColor:(UIButton *)btn {
    
    
    if(btn.selected==YES){
        btn.backgroundColor=btn.data.bgSelColor?:self.bgSelColor;
    }else if (btn.selected==NO){
        btn.backgroundColor= btn.data.bgColor?:self.bgColor;
    }
}

-(void)tagBtnClick:(UIButton*)button{
    button.selected=!button.selected;
    
    [self setBtnSelColor:button];
    [self didSelectItems:button];
}


-(void)didSelectItems:(UIButton *)currBtn {
    
    if (self.isMutiSel) {
        //保留顺序
        //        for(UIView*view in self.subviews){
        //
        //            if([view isKindOfClass:[UIButton class]]){
        //
        //                UIButton*tempBtn=(UIButton*)view;
        //                if (tempBtn.selected==YES) {
        //                    [arr addObject:_tagArr[tempBtn.tag-KBtnTag]];
        //                }
        //            }
        //        }
        //后选的排前面
        if (currBtn.selected) {
            if (self.selTagArr.count == self.maxSelNum && self.maxSelNum != 0) {
                currBtn.selected = NO;
                [self setBtnSelColor:currBtn];
                //已选最多了
                !self.didSelectHasMaxBlock?:self.didSelectHasMaxBlock();
                return;
            }
            if (self.selTagArr.count) {
                [self.selTagArr insertObject:currBtn.data atIndex:0];
            } else {
                [self.selTagArr addObject:currBtn.data];
            }
            
        } else {
            [self.selTagArr removeObject:currBtn.data];
        }
        
        
    } else {
        [self.selTagArr removeAllObjects];
        //单选
        for(UIView*view in self.subviews){
            if([view isKindOfClass:[UIButton class]]){
                
                UIButton*tempBtn=(UIButton*)view;
                if (tempBtn.selected==YES) {
                    tempBtn.selected = NO;
                    [self setBtnSelColor:tempBtn];
                }
            }
        }
        currBtn.selected = YES;
        [self setBtnSelColor:currBtn];
        [self.selTagArr addObject:currBtn.data];
        
    }
    !self.didSelectItemBlock?:self.didSelectItemBlock(self.selTagArr);
}

#pragma mark- Event
- (void)expandAction:(UIButton *)sender {

    self.isExpand = YES;
    [self setTagPrivateWithTagArray:[self.tagArr copy] selArr:[self.selTagArr copy]];
    sender.hidden = YES;
}


#pragma mark- Getting
- (NSMutableArray <TagItemModel *> *)tagArr {
    if (!_tagArr) {
        _tagArr = [[NSMutableArray alloc] init];
    }
    return _tagArr;
}


- (NSMutableArray <TagItemModel *> *)selTagArr {
    if (!_selTagArr) {
        _selTagArr = [[NSMutableArray  alloc] init];
    }
    return _selTagArr;
}

- (CGFloat)horPadding {
    if (!_horPadding) {
        return 7;
    }
    return _horPadding;
}

- (CGFloat)verPadding {
    if (!_verPadding) {
        return 3;
    }
    return _verPadding;
}

- (CGFloat)labHorMargin {
    if (!_labHorMargin) {
        return 10;
    }
    return _labHorMargin;
}
- (CGFloat)labVerMargin {
    if (!_labVerMargin) {
        return 10;
    }
    return _labVerMargin;
}

- (UIEdgeInsets)edgeInset {
    if (UIEdgeInsetsEqualToEdgeInsets(_edgeInset, UIEdgeInsetsZero)) {
        return UIEdgeInsetsMake(10, 10, 10, 10);
    }
    return _edgeInset;
}

- (int)limitNum {
    if (_limitNum == 0) {
        return 0;
    }
    return _limitNum;
}

- (UIButton *)expandBtn {
    if (!_expandBtn) {
        _expandBtn = [UIButton new];
//        _expandBtn.backgroundColor = [UIColor yellowColor];

        [_expandBtn addTarget:self action:@selector(expandAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_expandBtn setTitle:@"展开" forState:UIControlStateNormal];
        [_expandBtn setTitleColor:[UIColor blueColor] forState:UIControlStateNormal];
    }
    return _expandBtn;
}

@end
