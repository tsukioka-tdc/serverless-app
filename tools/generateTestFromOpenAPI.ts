// @ts-nocheck
/* eslint-disable */

// TODO 後で書く

// こんな感じのデータをopenapi(/spec)から生成したい
// そしたらそれを活用して、テストファイル自動生成
import { request } from "http";

const generateData = [
  {
    "/": {
      get: [
        {
          request: {
            query: {
              age: 22,
              name: "Tester",
            },
          },
          response: {
            message: "Hello Tester!",
          },
        },
      ],
    },
  },
];
