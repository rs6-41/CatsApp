import SwiftUI
import CachedAsyncImage
import Photos

struct PostImageView: View {
    @Binding var post: Post?
    @State var size: CGPoint = CGPoint(x:300,y:300)
    let maxWidth: CGFloat = 600
    @State var spacing = 2.5
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @AppStorage("flag_haptic_menu") var flag_haptic_menu = true
    @State private var imageModel = ImageViewModel()
    @AppStorage("flag_saveImage") var flag_saveImage = true
    
    var body: some View {
        GeometryReader { geo in
            VStack {
                if post?.imageURL.count ?? 0 == 1 {
                    CachedAsyncImage(
                        url: URL(
                            string:"\(post?.imageURL[0] ?? noImage)"
                        )
                    ) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width:size.x, height: size.y)
                            .clipped()
                            .contentShape(Rectangle())
                            .image3DTouch("\(post?.imageURL[0] ?? noImage)",$previewImage,$previewImageToggle,flag_haptic_menu,flag_saveImage, imageModel)
                            .accessibilityAddTraits(.isImage)
                            .accessibilityIgnoresInvertColors(true)
                    } placeholder: {
                        ProgressView()
                            .frame(width:size.x, height: size.y)
                            .background(.gray.opacity(0.1))
                    }
                    .onTapGesture {
                        Task {
                            previewImage = post?.imageURL[0] ?? noImage
                            previewImageToggle = true
                        }
                    }
                } else if post?.imageURL.count ?? 0 == 2 {
                    Grid(alignment: .center, horizontalSpacing: spacing, verticalSpacing: spacing) {
                        GridRow(alignment: .top) {
                            PostImageHalfView(image:post?.imageURL[0],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                            PostImageHalfView(image:post?.imageURL[1],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                        }
                    }
                    .frame(maxWidth:size.x, maxHeight: size.y)
                } else if post?.imageURL.count ?? 0 == 3 {
                    Grid(alignment: .center, horizontalSpacing: spacing, verticalSpacing: spacing) {
                        GridRow(alignment: .top) {
                            VStack(spacing:spacing) {
                                PostImageQuarterView(image:post?.imageURL[0],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                                PostImageQuarterView(image:post?.imageURL[1],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                            }
                            PostImageHalfView(image:post?.imageURL[2],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                        }
                    }
                    .frame(maxWidth:size.x, maxHeight: size.y)
                } else if post?.imageURL.count ?? 0 >= 4 {
                    Grid(alignment: .center, horizontalSpacing: spacing, verticalSpacing: spacing) {
                        GridRow(alignment: .top) {
                            PostImageQuarterView(image:post?.imageURL[0],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                            PostImageQuarterView(image:post?.imageURL[1],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                        }
                        GridRow(alignment: .top) {
                            PostImageQuarterView(image:post?.imageURL[2],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                            PostImageQuarterView(image:post?.imageURL[3],size:size,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                        }
                    }
                    .frame(maxWidth:size.x, maxHeight: size.y)
                }
            }.onAppear() {
                let width = CGFloat(min(geo.size.width, maxWidth))
                size.x = width
                size.y = (width / 16) * 9
            }
            .onChange(of: geo.size.width) {
                let width = CGFloat(min(geo.size.width, maxWidth))
                size.x = width
                size.y = (width / 16) * 9
            }
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.25), lineWidth: 2)
                    .frame(width:size.x, height: size.y)
            )
            .mask {
                RoundedRectangle(cornerRadius: 10)
                    .frame(width:size.x, height: size.y)
            }
        }
        .frame(maxWidth:.infinity, minHeight: size.y)
        .clipped()
        .contentShape(Rectangle())
    }
}

#Preview {
    PostImageView(post:.constant(SessionViewModel.previewData.posts[0]),previewImage:.constant(""),previewImageToggle:.constant(false))
}

// 1/2
struct PostImageHalfView: View {
    @State var image: String?
    @State var size: CGPoint
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @AppStorage("flag_haptic_menu") var flag_haptic_menu = true
    @State private var imageModel = ImageViewModel()
    @AppStorage("flag_saveImage") var flag_saveImage = true
    var body: some View {
        GeometryReader { geo in
            CachedAsyncImage(
                url: URL(string: image ?? "")
            ) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
                    .clipped()
                    .contentShape(Rectangle())
                    .image3DTouch(self.image ?? noImage,$previewImage,$previewImageToggle,flag_haptic_menu,flag_saveImage, imageModel)
                    .accessibilityAddTraits(.isImage)
                    .accessibilityIgnoresInvertColors(true)
            } placeholder: {
                ProgressView()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .background(.gray.opacity(0.1))
            }
        }
        .onTapGesture {
            Task {
                previewImage = image ?? noImage
                previewImageToggle = true
            }
        }
    }
}
// 1/4
struct PostImageQuarterView: View {
    @State var image: String?
    @State var size: CGPoint
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @AppStorage("flag_haptic_menu") var flag_haptic_menu = true
    @State private var imageModel = ImageViewModel()
    @AppStorage("flag_saveImage") var flag_saveImage = true
    var body: some View {
        GeometryReader { geo in
            CachedAsyncImage(
                url: URL(string: image ?? noImage)
            ) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
                    .clipped()
                    .contentShape(Rectangle())
                    .image3DTouch(self.image ?? noImage,$previewImage,$previewImageToggle,flag_haptic_menu,flag_saveImage, imageModel)
                    .accessibilityAddTraits(.isImage)
                    .accessibilityIgnoresInvertColors(true)
            } placeholder: {
                ProgressView()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .background(.gray.opacity(0.1))
            }
        }
        .onTapGesture {
            Task {
                previewImage = image ?? noImage
                previewImageToggle = true
            }
        }
    }
}

extension View {
    @ViewBuilder
        func image3DTouch(
            _ imageURL: String,
            _ previewImage: Binding<String>,
            _ previewImageToggle: Binding<Bool>,
            _ flag_haptic_menu: Bool,
            _ flag_saveImage: Bool,
            _ imageModel: ImageViewModel
        ) -> some View {
            self.contextMenu {
                if flag_saveImage {
                    Button {
                        Task {
                            await imageModel.save(imageURL)
                        }
                    } label: {
                        Label("image.preview.saveImage", systemImage: "square.and.arrow.down")
                    }
                }
            } preview: {
                if flag_haptic_menu {
                    CachedAsyncImage(
                        url: URL(string: imageURL)
                    ) { image in
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 400)
                    } placeholder: {
                        ProgressView()
                            .frame(width: 400, height: 225)
                            .background(.gray.opacity(0.1))
                    }
                    .onTapGesture {
                        Task {
                            previewImage.wrappedValue = imageURL
                            previewImageToggle.wrappedValue = true
                        }
                    }
                }
        }
    }
}
