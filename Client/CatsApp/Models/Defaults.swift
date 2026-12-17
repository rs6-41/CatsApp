import Foundation

//空データ
let noImage = "https://cat.rs6apps.com/images/noimg.jpg"
let NullUser:User = User(
    id: "",
    ssohash: "",
    deviceToken: [],
    displayname: "",
    icon: "",
    verification: false,
    hidden: false,
    profile:""
)

let NullPost:[Post] = [Post(
    id: "Null",
    postID: UUID().uuidString,
    title: "Null",
    catpunsTitle: "Meow",
    description: "Loading error",
    catpuns: "meow error!",
    imageURL: [
        noImage,
        noImage
    ],
    date: "2000-01-01 12:59:59",
    favorite: ["test2"],
    hidden: false,
    cattype: 1,
    ai: false
)]
