export const withoutDashes = (text: string): string =>
  text
    .replace(/&(?:mdash|#8212|#x2014);|[―⸺⸻]/gi, "—")
    .replace(/&(?:ndash|#8211|#x2013);/gi, "–")
    .replace(/(?<=\s)--+(?=\s)|(?<=[A-Za-z])--+(?=[A-Za-z])/g, "—")
    .replace(/(\d)[^\S\n]*—[^\S\n]*(?=\d)/g, "$1-")
    .replace(/^[^\S\n]*[—–][^\S\n]*/gm, "- ")
    .replace(/[^\S\n]*—[^\S\n]*/g, ", ")
    .replace(/[^\S\n]+–[^\S\n]+/g, ", ")
    .replace(/,[^\S\n]*([.,!?;:])/g, "$1")
    .replace(/,[^\S\n]*$/gm, "");
